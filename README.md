# MicVolumeLock

MicVolumeLock est une application macOS conçue pour surveiller et verrouiller le volume de vos microphones. Elle permet de définir un volume cible pour chaque micro et s’assure que ce volume reste constant, même si un utilisateur ou une application tente de le modifier.

### Fonctionnalités

- Liste et gestion des microphones connectés.
- Verrouillage automatique du volume sur chaque micro.
- Historique des logs pour suivre les actions de l'application.
- Sauvegarde des microphones surveillés et de leur niveau cible.
- Options de démarrage automatique au login.
- Minimisation dans la barre de menu (system tray) avec icône personnalisée.
- Interface utilisateur simple avec onglets pour Microphones, Paramètres et Logs.

### Installation

1. Clonez le projet :
```bash
git clone https://github.com/aerodomigue/MicVolumeLock
````

2. Ouvrez le projet dans Xcode.
3. Build & Run (⌘R) pour tester l'application.
4. Pour un usage quotidien, ajoutez l'app au login pour démarrer automatiquement.

### Usage

1. Ouvrez l'application.
2. Dans l’onglet **Mics**, cliquez sur **Add Microphones** pour sélectionner les périphériques à surveiller.
3. Ajustez le volume cible via les sliders.
4. L’application verrouillera automatiquement le volume des micros sélectionnés.
5. Consultez l’onglet **Logs** pour suivre les actions.

### Requirements

* macOS 13 ou supérieur.
* Xcode 15 ou supérieur (pour compiler).

### License

MIT License

```

---

## Description courte

> MicVolumeLock est une application macOS qui verrouille le volume de vos microphones pour qu’il reste constant, avec démarrage automatique, minimisation dans la barre de menu et suivi des logs.

---

## Message de release (par exemple v1.0)

**MicVolumeLock v1.0 – Release**

- Ajout de la surveillance automatique des microphones.
- Possibilité de définir et verrouiller un volume cible.
- Sauvegarde des microphones surveillés et de leur volume.
- Démarrage automatique au login activé.
- Minimisation dans la barre de menu (system tray) sans icône dans le Dock.
- Interface utilisateur avec onglets pour Microphones, Paramètres et Logs.
- Logs détaillés et consultables dans l’interface.

---
```
