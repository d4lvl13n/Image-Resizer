# SmartWebP - Installation

## 🚀 Installation Rapide

1. **Décompresser** le fichier ZIP
2. **Déplacer** `SmartWebP.app` dans votre dossier Applications (optionnel)
3. **Clic droit** sur l'app → **Ouvrir** (important : pas double-clic la première fois !)
4. Cliquer sur **"Ouvrir"** dans le dialogue de sécurité
5. L'app va se lancer - vous pouvez maintenant l'utiliser normalement !

## ⚠️ Pourquoi "Clic droit → Ouvrir" ?

macOS Gatekeeper protège votre Mac contre les apps non signées par Apple. 
SmartWebP est signée localement mais pas encore notarisée par Apple.

**Première ouverture uniquement :**
- ❌ Double-clic → Bloqué par macOS
- ✅ Clic droit → Ouvrir → Fonctionne !

**Après la première ouverture :** Double-clic fonctionne normalement.

## 📋 Configuration Requise

- **macOS** 13.0 (Ventura) ou plus récent
- **Architecture** : Apple Silicon (M1/M2/M3) ou Intel
- **Espace disque** : ~5 MB

## 🎯 Utilisation

1. Lancer l'app
2. Glisser-déposer des images (JPG, PNG, HEIC, etc.)
3. Choisir le dossier de sortie
4. Cliquer sur "Convert to .webp"
5. Vos images optimisées sont créées en format WebP !

## 🔧 Dépannages

### "L'application ne peut pas être ouverte"
**Solution :** Clic droit → Ouvrir (au lieu de double-clic)

### Ou via Terminal :
```bash
xattr -cr /path/to/SmartWebP.app
```

### L'app ne trouve pas cwebp
L'app contient le binaire `cwebp` intégré. Si le problème persiste :
```bash
brew install webp
```

## 💬 Support

Pour tout problème ou suggestion :
- 🌐 **Site web** : [smartwebp.com](https://smartwebp.com)
- 📧 **Email** : support@smartwebp.com

## 📝 Licence

Voir le fichier LICENSE dans le dépôt du projet.

---

**Note :** Cette version est une pre-release pour tests. Une version signée et notarisée par Apple sera disponible prochainement pour éviter les avertissements de sécurité.

