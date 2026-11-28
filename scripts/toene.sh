#!/bin/bash
# Legt zwei Ton-Dateien in die iPhone-App:
#  ton.wav     = Erinnerungston (Zwei-Klang), wenn in den App-Einstellungen "Ton" an ist
#  lautlos.wav = Stille, wenn "Ton" aus ist
set -e
python3 - <<'PY'
import wave, math, struct
rate = 44100
def schreiben(name, frames):
    w = wave.open('ios/App/App/' + name, 'wb')
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate)
    w.writeframes(frames); w.close()
schreiben('lautlos.wav', b'\x00\x00' * (rate // 10))
daten = bytearray()
for freq, dauer in ((880, 0.22), (1320, 0.45)):
    n = int(rate * dauer)
    for i in range(n):
        t = i / rate
        huelle = min(1.0, i / (rate * 0.01)) * math.exp(-4.0 * t)
        daten += struct.pack('<h', int(0.6 * 32767 * huelle * math.sin(2 * math.pi * freq * t)))
schreiben('ton.wav', bytes(daten))
PY
gem list -i xcodeproj >/dev/null || sudo gem install xcodeproj --no-document
ruby <<'RB'
require 'xcodeproj'
p = Xcodeproj::Project.open('ios/App/App.xcodeproj')
t = p.targets.find { |x| x.name == 'App' }
g = p.main_group['App']
%w[lautlos.wav ton.wav].each do |name|
  next if g.files.any? { |f| f.path == name }
  f = g.new_file(name)
  t.add_resources([f])
end
p.save
puts 'ton.wav und lautlos.wav eingebaut'
RB
