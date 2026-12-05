Irys – Discord Rich Presence

Affiche ta partie d'Irys – Simulation Géopolitique directement sur ton profil Discord : nom de ton État, jour de simulation, satisfaction et trésorerie, mis à jour automatiquement via l'API de jeu Irys.

⚠️ Projet communautaire non officiel. Il n'est affilié ni à Irys ni à Discord.
Aucune approbation n'a été reçue de tiers ; cependant, Irys a été informée de la création de ce fichier à disposition des joueurs.

Aperçu

Sur ton profil, sous « Joue à… », Discord affiche :

Ligne 1 : le nom de ton État et le jour de simulation (ex. Royaume d'Aurélys - Jour 13)
Ligne 2 : ta satisfaction et ta trésorerie (ex. Satisfaction 46% | Trésor 2M ¤)
Grande image : le logo Irys (au survol : « IRYS »)
Petite image : ton drapeau (au survol : le nom de ton État)
Un chronomètre depuis le lancement du script
Un bouton « Découvre Irys » vers playirys.com

Prérequis
Windows 10 ou 11 (PowerShell est déjà inclus, rien à installer)
L'application Discord de bureau (pas la version navigateur)
Ton lien Rich Presence personnel fourni par le jeu (il commence par https://playirys.com/)
Installation et utilisation
Télécharge irys-discord.bat.
Ouvre Discord, puis double-clique sur le fichier.
Au premier lancement, colle :
ton lien Token Rich Presence Irys ;
le lien de l'image de ton drapeau (facultatif : appuie sur Entrée pour passer).
Laisse la fenêtre ouverte pendant que tu joues. Ferme-la pour arrêter l'affichage.

Tes réglages sont enregistrés : aux lancements suivants, appuie simplement sur Entrée. Pour changer de lien ou de drapeau, tape C à l'écran de démarrage.

Trouver le lien de ton drapeau

Fais un clic droit sur ton drapeau (sur le site ou dans le jeu), puis Copier l'adresse de l'image. Le lien doit commencer par https://. Si l'image ne s'affiche pas sur Discord, essaie avec une version PNG ou JPG.

Questions fréquentes

Windows affiche « Windows a protégé votre ordinateur ». C'est normal pour un fichier .bat téléchargé. Clique sur Informations complémentaires, puis Exécuter quand même. Tu peux ouvrir le fichier avec le Bloc-notes pour lire son contenu avant de le lancer.

« Discord est introuvable ». Ouvre l'application Discord de bureau avant de lancer le script. La version navigateur ne fonctionne pas.

Je ne vois pas mon bouton sur mon profil. Discord ne montre jamais ses propres boutons à l'utilisateur. Les autres personnes le voient (sur ordinateur).

Le lien est refusé. Il doit être complet et commencer par https://playirys.com/. Tape C au démarrage pour le saisir à nouveau.

Comment supprimer mes réglages ? Supprime le dossier %APPDATA%\IrysPresence (colle ce chemin dans la barre d'adresse de l'Explorateur de fichiers).

Confidentialité et sécurité
Le script n'utilise aucun token Discord et ne demande jamais tes identifiants Discord.
Ton lien Irys et ton lien de drapeau sont enregistrés uniquement sur ton ordinateur, dans %APPDATA%\IrysPresence\config.json. Ils ne sont pas dans le script.
Le script communique seulement avec :
playirys.com, pour lire les données de ta partie ;
ton application Discord locale, pour afficher la présence.
Ton lien Irys est personnel : ne le partage pas.
Fonctionnement

Le script .bat lance PowerShell, lit les données de ton lien toutes les 60 secondes, puis envoie l'activité à Discord via son canal local (IPC), de la même façon que n'importe quel jeu compatible Rich Presence.

Avertissement

Ce projet est fourni tel quel, sans garantie. « Discord » et « Irys » appartiennent à leurs propriétaires respectifs ; aucun logo ou élément protégé n'est distribué dans ce dépôt.
Le logo Irys est utilisé par l'ID Application pour pouvoir l'afficher, cependant le logo appartient à son propriétaire.

Licence

Distribué sous licence MIT.
