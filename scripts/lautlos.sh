#!/bin/bash
# Legt eine stille Ton-Datei (lautlos.wav) in die iPhone-App.
# Ist in den App-Einstellungen "Ton" aus, nutzen die Erinnerungen diese Datei und bleiben still.
set -e
python3 - <<'PY'
import wave
w = wave.open('ios/App/App/lautlos.wav', 'wb')
w.setnchannels(1)
w.setsampwidth(2)
w.setframerate(8000)
w.writeframes(b'\x00\x00' * 800)
w.close()
PY
gem list -i xcodeproj >/dev/null || sudo gem install xcodeproj --no-document
ruby <<'RB'
require 'xcodeproj'
p = Xcodeproj::Project.open('ios/App/App.xcodeproj')
t = p.targets.find { |x| x.name == 'App' }
g = p.main_group['App']
unless g.files.any? { |f| f.path == 'lautlos.wav' }
  f = g.new_file('lautlos.wav')
  t.add_resources([f])
  p.save
end
puts 'lautlos.wav eingebaut'
RB
