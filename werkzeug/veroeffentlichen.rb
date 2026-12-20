#!/usr/bin/ruby
# Lädt die App zu GitHub hoch; GitHub Pages zeigt sie danach unter https://KONTO.github.io/einkaufsplaner/
# Aufruf im Projektordner: ruby werkzeug/veroeffentlichen.rb "Was sich geändert hat"
# Braucht nur das GitHub-Programm gh (angemeldet mit "gh auth login"), kein git.
require 'json'
require 'digest'
require 'open3'

REPO = 'einkaufsplaner'
WURZEL = File.expand_path('..', __dir__)
# Nur diese Dateien landen im öffentlichen Repository. Backups oder anderes im Ordner bleiben auf dem Mac.
APP = %w[index.html manifest.json bls.json bls.js lib/zxing.min.js lib/zxing-LICENSE.txt icons/icon.svg icons/apple-touch-icon.png
         icons/icon-192.png icons/icon-512.png icons/maskable-192.png icons/maskable-512.png]
DATEIEN = APP + ['design.html', 'lib/lucide-LICENSE.txt', 'sw.js', 'README.md', '.gitignore', '.nojekyll', 'werkzeug/icons.rb', 'werkzeug/veroeffentlichen.rb', 'Einkaufsplaner starten.command']
GH = [File.expand_path('~/.local/bin/gh'), '/opt/homebrew/bin/gh', '/usr/local/bin/gh'].find { |x| File.executable?(x) } || 'gh'

def gh(pfad, methode = 'GET', daten = nil, darf_fehlen = false)
  args = [GH, 'api', '-X', methode, pfad]
  args += ['--input', '-'] if daten
  aus, fehler, st = Open3.capture3(*args, stdin_data: daten ? JSON.generate(daten) : '')
  return aus.strip.empty? ? {} : JSON.parse(aus) if st.success?
  return nil if darf_fehlen && fehler =~ /HTTP (404|409)/
  abort "GitHub meldet einen Fehler bei #{pfad}:\n#{fehler}"
end

fehlt = DATEIEN.reject { |d| File.file?(File.join(WURZEL, d)) }
abort "Es fehlen Dateien: #{fehlt.join(', ')}" unless fehlt.empty?

# Neue Version nur, wenn sich an der App etwas geändert hat
sw = File.join(WURZEL, 'sw.js')
text = File.read(sw)
ohne = text.sub(/^const VERSION = '.*';$/, '')
version = Digest::SHA256.hexdigest(APP.map { |d| File.binread(File.join(WURZEL, d)) }.join + ohne.b)[0, 10]
File.write(sw, text.sub(/^const VERSION = '.*';$/, "const VERSION = '#{version}';"))
puts "Version #{version}"
exit if ARGV.delete('--nur-version')

abort 'Du bist noch nicht bei GitHub angemeldet. Bitte zuerst: gh auth login' unless system(GH, 'auth', 'status', out: File::NULL, err: File::NULL)
ich = gh('user')
konto = ich['login']
basis = "repos/#{konto}/#{REPO}"
neu = false
unless gh(basis, 'GET', nil, true)
  gh('user/repos', 'POST', { name: REPO, description: 'Einkaufsplaner als Web-App', private: false, auto_init: true, homepage: "https://#{konto}.github.io/#{REPO}/" })
  puts "Repository #{konto}/#{REPO} angelegt"
  neu = true # GitHubs Start-Version trägt die E-Mail-Adresse des Kontos; sie wird gleich ersetzt
  sleep 3
end

zweig = gh(basis)['default_branch']
kopf = gh("#{basis}/git/ref/heads/#{zweig}")['object']['sha']
baum_alt = gh("#{basis}/git/commits/#{kopf}")['tree']['sha']
eintraege = DATEIEN.map do |d|
  blob = gh("#{basis}/git/blobs", 'POST', { content: [File.binread(File.join(WURZEL, d))].pack('m0'), encoding: 'base64' })
  { path: d, mode: d.end_with?('.command') ? '100755' : '100644', type: 'blob', sha: blob['sha'] }
end
baum = gh("#{basis}/git/trees", 'POST', { tree: eintraege })['sha']
if baum == baum_alt
  puts 'Auf GitHub ist schon alles aktuell.'
else
  wer = { name: konto, email: "#{ich['id']}+#{konto}@users.noreply.github.com" } # so wird die echte E-Mail-Adresse nicht öffentlich
  commit = gh("#{basis}/git/commits", 'POST', { message: ARGV[0] || "Version #{version}", tree: baum, parents: neu ? [] : [kopf], author: wer, committer: wer })['sha']
  gh("#{basis}/git/refs/heads/#{zweig}", 'PATCH', { sha: commit, force: neu })
  puts "#{DATEIEN.size} Dateien hochgeladen"
end
gh("#{basis}/pages", 'POST', { source: { branch: zweig, path: '/' } }) unless gh("#{basis}/pages", 'GET', nil, true)
url = "https://#{konto}.github.io/#{REPO}/"

print 'Warte, bis GitHub die Seite fertig hat '
60.times do
  if `curl -s -m 10 #{url}sw.js?t=#{Time.now.to_i}`.include?("'#{version}'")
    puts "\nFertig: #{url}"
    exit
  end
  print '.'
  sleep 5
end
puts "\nDas dauert länger als sonst. Schau in ein paar Minuten nach: #{url}"
