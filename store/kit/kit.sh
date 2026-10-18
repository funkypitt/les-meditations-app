#!/usr/bin/env bash
# Kit de mise à jour des fiches « Les méditations » — à lancer depuis le dossier du kit, sur le Mac.
#   ./kit.sh deps          vérifie Homebrew + fastlane (installe fastlane s'il manque)
#   ./kit.sh pull          télécharge les fiches ACTUELLES des deux boutiques dans fastlane/pulled/ (sauvegarde)
#   ./kit.sh check         compare les langues du kit avec celles en ligne, longueurs des textes, dimensions des images
#   ./kit.sh play-dry      validation Play sans rien envoyer
#   ./kit.sh play          envoie la fiche Play (textes + images)
#   ./kit.sh play-promote  build 50012 : beta → production en BROUILLON
#   ./kit.sh ios [BUILD]   envoie la fiche App Store + captures sur 50.0.12, sans soumettre
set -euo pipefail
cd "$(dirname "$0")"
[ -f fastlane/.env ] && set -a && . fastlane/.env && set +a
export FASTLANE_SKIP_UPDATE_CHECK=1 FASTLANE_OPT_OUT_USAGE=1 FASTLANE_HIDE_CHANGELOG=1

asc_args() {   # options d'authentification pour les commandes deliver en ligne de commande
  if [ -n "${ASC_KEY_ID:-}" ]; then
    python3 - <<PY > fastlane/.asc_key.json
import json,os
print(json.dumps({"key_id":os.environ["ASC_KEY_ID"],"issuer_id":os.environ["ASC_ISSUER_ID"],
  "key":open(os.environ["ASC_KEY_PATH"]).read(),"in_house":False}))
PY
    echo "--api_key_path fastlane/.asc_key.json"
  else echo "--username ${FASTLANE_USER:?FASTLANE_USER ou ASC_KEY_ID requis}"; fi
}

case "${1:-}" in
  deps)
    command -v brew >/dev/null || { echo "Homebrew manque : https://brew.sh (puis relancer)"; exit 1; }
    command -v fastlane >/dev/null || brew install fastlane
    fastlane --version | tail -1 ;;
  pull)
    rm -rf fastlane/pulled; mkdir -p fastlane/pulled/android fastlane/pulled/ios
    echo "== Google Play (fiche actuelle → fastlane/pulled/android)"
    fastlane supply init --package_name enpleineconscience.lesmeditations --json_key "${PLAY_JSON_KEY:?PLAY_JSON_KEY requis}" --metadata_path fastlane/pulled/android
    echo "== App Store (fiche + captures actuelles → fastlane/pulled/ios)"
    fastlane deliver download_metadata --app_identifier ch.enpleineconscience.lesmeditations --metadata_path fastlane/pulled/ios/metadata $(asc_args) --force
    fastlane deliver download_screenshots --app_identifier ch.enpleineconscience.lesmeditations --screenshots_path fastlane/pulled/ios/screenshots $(asc_args) --force || true
    echo "Langues en ligne — Play : $(ls fastlane/pulled/android) ; App Store : $(ls fastlane/pulled/ios/metadata 2>/dev/null | grep -v '\.txt$' | tr '\n' ' ')" ;;
  check)
    python3 - <<'PY'
import os, struct
lim={'title':30,'short_description':80,'full_description':4000,'50012':500,'name':30,'subtitle':30,'keywords':100,'promotional_text':170,'description':4000,'release_notes':4000}
def png(p):
    with open(p,'rb') as f: f.read(16); return struct.unpack('>II', f.read(8))
ok=True
for store,base in (('Play','fastlane/metadata/android'),('App Store','fastlane/metadata/ios')):
    kit=sorted(d for d in os.listdir(base) if os.path.isdir(f'{base}/{d}'))
    live_dir={'Play':'fastlane/pulled/android','App Store':'fastlane/pulled/ios/metadata'}[store]
    live=sorted(d for d in os.listdir(live_dir) if os.path.isdir(f'{live_dir}/{d}')) if os.path.isdir(live_dir) else None
    print(f'{store}: kit={kit} en ligne={live if live is not None else "(faire ./kit.sh pull)"}')
    if live is not None:
        for l in kit:
            if l not in live: print(f'  !! {l} n\'existe pas en ligne : l\'envoyer AJOUTERAIT cette langue — supprimer {base}/{l} si ce n\'est pas voulu'); ok=False
for root,_,fs in os.walk('fastlane/metadata'):
    for f in fs:
        p=os.path.join(root,f)
        if f.endswith('.txt'):
            n=len(open(p,encoding='utf8').read().rstrip('\n')); l=lim.get(f[:-4])
            if l and n>l: print(f'  !! {p}: {n} > {l} caractères'); ok=False
        elif f.endswith('.png'):
            w,h=png(p); want={'icon.png':(512,512),'featureGraphic.png':(1024,500)}.get(f,(1080,1920))
            if (w,h)!=want: print(f'  !! {p}: {w}x{h}, attendu {want}'); ok=False
for f in sorted(os.listdir('fastlane/screenshots/ios/fr-FR')):
    w,h=png('fastlane/screenshots/ios/fr-FR/'+f)
    if (w,h) not in ((1320,2868),(2064,2752)): print(f'  !! captures iOS {f}: {w}x{h}'); ok=False
print('OK : textes dans les limites, images aux bonnes dimensions.' if ok else 'Des points à régler avant d\'envoyer.')
PY
    ;;
  play-dry)     fastlane android listing dry:true ;;
  play)         fastlane android listing ;;
  play-promote) fastlane android promote ;;
  ios)          if [ -n "${2:-}" ]; then fastlane ios listing build:"$2"; else fastlane ios listing; fi ;;
  *) sed -n '2,10p' "$0"; exit 2 ;;
esac
