#!/usr/bin/ruby
# Erzeugt alle App-Icons aus icons/icon.svg. Braucht nur den Mac selbst (sips).
# Aufruf im Projektordner: ruby werkzeug/icons.rb
require 'tmpdir'

ORDNER = File.expand_path('../icons', __dir__)
svg = File.read(File.join(ORDNER, 'icon.svg'))
rund = svg.sub('id="flaeche"', 'id="flaeche" rx="224"') # abgerundete Ecken, außen durchsichtig
abort 'In icon.svg fehlt <rect id="flaeche">.' if rund == svg

# iOS und maskable: volle Fläche, das Gerät rundet die Ecken selbst
{ 'apple-touch-icon.png' => [svg, 180], 'icon-192.png' => [rund, 192], 'icon-512.png' => [rund, 512],
  'maskable-192.png' => [svg, 192], 'maskable-512.png' => [svg, 512] }.each do |name, (bild, px)|
  Dir.mktmpdir do |tmp|
    quelle = File.join(tmp, 'icon.svg'); ziel = File.join(ORDNER, name)
    File.write(quelle, bild)
    gut = system('sips', '-s', 'format', 'png', '-z', px.to_s, px.to_s, quelle, '--out', ziel, out: File::NULL, err: File::NULL)
    abort "#{name} konnte nicht erzeugt werden." unless gut && File.size?(ziel)
    puts "#{name} (#{px} × #{px})"
  end
end
