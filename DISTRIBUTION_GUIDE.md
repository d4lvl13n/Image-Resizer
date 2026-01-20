# 📤 Guide de Distribution

## Comment Partager Votre App avec d'Autres

### ✅ Package Prêt à Envoyer

Votre app est maintenant packagée et prête à être partagée :

```
📦 dist/ImageBatchWebPConverter.zip (2.5 MB)
   ├── ImageBatchWebPConverter.app
   └── LISEZMOI.md (instructions pour l'utilisateur)
```

---

## 🚀 Option 1 : Distribution Simple (Amis/Tests)

### Pour vous (Créer le package)

```bash
./scripts/prepare_for_distribution.sh
```

Cela crée `dist/ImageBatchWebPConverter.zip` prêt à envoyer.

### Envoyer le fichier via :
- 📧 Email (2.5 MB)
- 💬 Messages / WhatsApp
- ☁️ WeTransfer, Dropbox, Google Drive
- 🔗 GitHub Releases (si repo public)

### Pour l'utilisateur (Installer)

1. **Télécharger** et décompresser le ZIP
2. **Clic droit** sur `ImageBatchWebPConverter.app` → **Ouvrir**
3. Cliquer **"Ouvrir"** dans le dialogue
4. ✅ L'app fonctionne !

**⚠️ Avertissement de sécurité :** macOS va afficher un message du type :
> "ImageBatchWebPConverter ne peut pas être ouvert car le développeur ne peut pas être vérifié"

C'est normal pour les apps non notarisées. **Clic droit → Ouvrir** contourne cet avertissement en toute sécurité.

---

## 🏢 Option 2 : Distribution Professionnelle (Recommandée pour diffusion large)

Pour éviter TOUT avertissement de sécurité, vous devez signer et notariser l'app avec Apple.

### Prérequis
- Compte Apple Developer (99 €/an)
- Certificat "Developer ID Application"

### Étapes

#### 1. Signer avec votre Developer ID

```bash
# Lister vos certificats disponibles
security find-identity -v -p codesigning

# Signer l'app
codesign --force --deep --options runtime \
  --sign "Developer ID Application: Votre Nom (TEAMID)" \
  --timestamp \
  dist/ImageBatchWebPConverter.app

# Vérifier la signature
codesign -dv --verbose=4 dist/ImageBatchWebPConverter.app
```

#### 2. Créer un archive pour la notarisation

```bash
# Créer un ZIP
ditto -c -k --keepParent \
  dist/ImageBatchWebPConverter.app \
  dist/ImageBatchWebPConverter-notarize.zip
```

#### 3. Notariser avec Apple

```bash
# Créer un mot de passe spécifique à l'app sur appleid.apple.com
# Puis soumettre pour notarisation

xcrun notarytool submit dist/ImageBatchWebPConverter-notarize.zip \
  --apple-id votre@email.com \
  --team-id VOTRE_TEAM_ID \
  --password "xxxx-xxxx-xxxx-xxxx" \
  --wait

# Si succès, agrafer le ticket de notarisation
xcrun stapler staple dist/ImageBatchWebPConverter.app
```

#### 4. Créer un DMG professionnel (optionnel)

```bash
# Créer un DMG
hdiutil create -volname "ImageBatchWebPConverter" \
  -srcfolder dist/ImageBatchWebPConverter.app \
  -ov -format UDZO \
  dist/ImageBatchWebPConverter.dmg

# Ou utiliser create-dmg pour un DMG stylé
brew install create-dmg

create-dmg \
  --volname "ImageBatchWebPConverter" \
  --window-pos 200 120 \
  --window-size 600 400 \
  --icon-size 100 \
  --icon "ImageBatchWebPConverter.app" 175 190 \
  --hide-extension "ImageBatchWebPConverter.app" \
  --app-drop-link 425 190 \
  "dist/ImageBatchWebPConverter.dmg" \
  "dist/ImageBatchWebPConverter.app"
```

---

## 📊 Comparaison des Options

| Critère | Option 1 (Simple) | Option 2 (Pro) |
|---------|-------------------|----------------|
| **Coût** | Gratuit | 99 €/an |
| **Temps setup** | 1 minute | ~30 minutes |
| **Avertissement sécurité** | Oui (contournable) | Non |
| **Pour qui** | Amis, bêta-testeurs | Public, clients |
| **Distribution** | ZIP direct | DMG/Mac App Store |

---

## 🎯 Recommandations par Usage

### Pour Tests Internes / Amis
✅ **Option 1** - Envoyez simplement le ZIP avec les instructions

### Pour Distribution Publique
✅ **Option 2** - Investissez dans la signature et notarisation

### Pour Mac App Store
📱 Configuration additionnelle requise (sandboxing strict, review Apple)

---

## 🔒 Sécurité et Confiance

### Pourquoi macOS bloque les apps non signées ?

macOS Gatekeeper protège les utilisateurs contre les malwares. Les apps doivent être :
1. **Signées** avec un certificat Developer ID
2. **Notarisées** par Apple (scannées pour malware)

Votre app actuelle est **signée "ad-hoc"** (localement) mais pas **notarisée**.

### Est-ce sûr de contourner avec "Clic droit → Ouvrir" ?

**Oui**, SI l'utilisateur vous fait confiance et connaît la source de l'app.
C'est la méthode officielle d'Apple pour installer des apps de développeurs connus.

**Documentation Apple :** https://support.apple.com/guide/mac-help/open-a-mac-app-from-an-unidentified-developer-mh40616

---

## 📝 Instructions à Donner aux Utilisateurs

Copiez-collez ce message :

```
Salut !

Je t'envoie mon app ImageBatchWebPConverter pour convertir des images en WebP.

📥 Installation :
1. Télécharge et décompresse le ZIP
2. Clic droit sur ImageBatchWebPConverter.app → Ouvrir
3. Clique "Ouvrir" dans le message de sécurité
4. C'est bon ! Tu peux l'utiliser normalement

⚠️ Important : La PREMIÈRE fois, tu dois faire "Clic droit → Ouvrir"
(pas un double-clic), sinon macOS va bloquer l'app.

📖 Un fichier LISEZMOI.md est inclus dans le ZIP avec plus de détails.

Bon test ! 🚀
```

---

## 🚨 Troubleshooting Commun

### "App endommagée" / "Impossible d'ouvrir"
```bash
# Sur le Mac de l'utilisateur
xattr -cr /path/to/ImageBatchWebPConverter.app
```

### "cwebp not found"
L'app inclut cwebp. Si erreur, installer via Homebrew :
```bash
brew install webp
```

### Permission refusée
```bash
chmod +x /path/to/ImageBatchWebPConverter.app/Contents/MacOS/ImageBatchWebPConverter
```

---

## 📦 Automatiser la Distribution

Pour automatiser à chaque release :

```bash
# Build, package, et prépare pour distribution
./scripts/package_app.sh && ./scripts/prepare_for_distribution.sh

# Résultat : dist/ImageBatchWebPConverter.zip prêt à envoyer
```

Vous pouvez ajouter ça à un GitHub Action ou script CI/CD.

---

## 🎓 Ressources

- [Apple Code Signing Guide](https://developer.apple.com/library/archive/documentation/Security/Conceptual/CodeSigningGuide/)
- [Apple Notarization Guide](https://developer.apple.com/documentation/security/notarizing_macos_software_before_distribution)
- [create-dmg tool](https://github.com/create-dmg/create-dmg)

---

**💡 Astuce :** Pour une première diffusion, commencez avec l'Option 1 pour tester avec quelques personnes. Si l'app a du succès, investissez dans l'Option 2 pour une distribution plus large.

