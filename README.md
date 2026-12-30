# ReNo Mellow Scripts – scripts Lua gratuits pour REAPER

Les plug-ins JSFX **ReNo Mellow** (compresseurs, EQ, couleur, instruments) sont dans un dépôt séparé :
<https://github.com/renothestraws/reno-mellow>

## Scripts

| Script | Description |
|---|---|
| **REABACK** | Lancement des backing tracks sur scène : setlist de régions (une chanson = une région mère), transport, Live loop, bouton **External Synchronization** (synchro externe activée à l'arrêt ou en pause, coupée 5 s après le début de la lecture), fin de chaque chanson réglable (**Stop**, **Pause** de N secondes puis relance, **Continue**, réglage propre à chaque set), boucle automatique des régions filles (infinie ou N tours), contrôle à distance depuis un téléphone et prompteur de paroles / accords pour tablette. Fournit 9 actions, 2 pages web, un project template et des icônes de barre d'outils. **Export to B.Beat** (Reaback Set up) : stems nommés par sortie, click, MIDI + paroles, vidéo et grilles PDF prêts pour le B.Beat Manager. **Sous-titres vidéo** depuis les notes de la piste Lyrics. Manuel : [FR](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/REABACK/REABACK_manuel_FR.pdf) · [EN](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/REABACK/REABACK_manual_EN.pdf) |
| **ReNo Mellow - Recording Buddy** | Répéter puis enregistrer une boucle en plusieurs passes : chaque passe a son pré-roll (mesures ou ms), sa vitesse de lecture (hauteur conservée), son mode (Listen, Play avec les pistes armées muettes sous la boucle, Record en auto punch, Move on pour avancer dans l'arrangement), sa pause et, au choix, sa propre boucle. Séquences sauvegardables (Default, 4 takes, Practice fournies), mini Display et actions Start-Stop / Stop. Manuel : [FR](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/RecordingBuddy/RecordingBuddy_manuel_FR.pdf) · [EN](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/RecordingBuddy/RecordingBuddy_manual_EN.pdf) |
| **ReNo Mellow - Strip Buddy** | Fenêtre de « strips » (presets de pistes) : un clic applique le strip aux pistes sélectionnées (nom numéroté, tag [ABC] et tag 2 ([KIK][DRM]), couleur, icône, layouts TCP/MCP, entrée d'enregistrement ou record output (stereo, mono, MIDI), sorties (master / parent, sorties hardware audio et MIDI), pan mode, type de metering, FX chain (ajoutée ou en remplacement, au choix), FX d'entrée, board sauvegardé de Board Buddy, enveloppes visibles, nom des items, normalisation LUFS / RMS / peak, groupe et ses flags). Couleur par dossier et banques de couleurs. Onglet Setup en tableau, une case vide est ignorée. Manuel : [FR](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/StripBuddy/StripBuddy_manuel_FR.pdf) · [EN](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/StripBuddy/StripBuddy_manual_EN.pdf) |
| **ReNo Mellow - Tool Buddy** (ex Swiss Army Knife) | Un même raccourci, plusieurs outils : on choisit l'outil actif dans une toolbox et trois raccourcis au choix (ex. W / Shift+W / Ctrl+W) lancent son action principale, alt ou alt 2. Deux versions séparées, arrangement (section Main) et éditeur MIDI (section MIDI Editor), chacune avec sa toolbox, sa bulle Display qui affiche l'outil actif, 24 outils, Next / Previous tool. Manuel : [FR](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/ToolBuddy/ToolBuddy_manuel_FR.pdf) · [EN](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/ToolBuddy/ToolBuddy_manual_EN.pdf) |
| **ReNo Mellow - Grid Buddy** | La grille de l'arrangement et de l'éditeur MIDI dans une fenêtre à 2 onglets : type (straight, triplet, quintolet, septolet, pointé, swing), tailles de 1/128 à 4, diviseur et limites, snap, et **Link MIDI editor** (même grille dans l'arrangement et l'éditeur MIDI). Deux mini Displays flottants indépendants, arrangement et éditeur MIDI (molette = taille, clic = menu, Alt = swing) et actions isolées pour les raccourcis (molette, plus large / plus étroite, swing), en double pour l'éditeur MIDI. D'après Gridbox de FeedTheCat. Manuel : [FR](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/GridBuddy/GridBuddy_manuel_FR.pdf) · [EN](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/GridBuddy/GridBuddy_manual_EN.pdf) |
| **ReNo Mellow - Chord Buddy** | Roue des quintes pour écrire des accords dans l'éditeur MIDI : un clic pose l'accord au curseur (longueur de la grille ×1 / ×2 / ×4 ou 1 mesure) et le curseur passe à la fin pour enchaîner. Roue qui pivote (la tonalité en haut est active, ses accords en couleur avec leurs degrés, majeur / mineur), inversion de −3 à +3 par case, octave au centre, types 7 / maj7 / 6 / sus2 / sus4 / add9, inversion **Auto** (voice leading), basse ajoutée, voicings Close / Open / Drop 2, strum et humanize, mini clavier. **Display** : nom de l'accord sous le curseur et export des accords sélectionnés (item sur une piste « Chords », take marker, text event, notation event). Manuel : [FR](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/ChordBuddy/ChordBuddy_manuel_FR.pdf) · [EN](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/ChordBuddy/ChordBuddy_manual_EN.pdf) |
| **ReNo Mellow - Drum Buddy** | Fills de batterie dans l'éditeur MIDI, pensés comme un batteur. Trois batteurs fournis : Charlie (rock-pop), Mike (metal), Buddie (jazz-gospel). Chaque projet a son **batteur** : sa drum map, sa façon de jouer (vélocités, flas et drags, humanize, Rush / Laid back, densité) et ses **24 chops** sur des pads (un clic = chop inséré au curseur). Les chops ne contiennent que les groupes et le sticking : un coup = un pas de la grille de l'éditeur MIDI. **Editor** : presets de rudiments et de découpages (3+3+2, 5+5+6…), groupes, sticking (R / L / K / fla / drag, accents, ghost notes) et orchestration coup par coup ou par groupe. **Again**, **Vary** (nouvelle orchestration), **Random** (nouveau fill dans le style du batteur), **Display** flottant. Manuel : [FR](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/DrumBuddy/DrumBuddy_manuel_FR.pdf) · [EN](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/DrumBuddy/DrumBuddy_manual_EN.pdf) |
| **ReNo Mellow - Mousewheel Buddy** | Molette intelligente pour l'arrangement et l'éditeur MIDI : l'action lancée dépend de la zone survolée (règle, item, enveloppe, piste, zone vide, mixer, transport ; dans l'éditeur MIDI : règle, notes, lignes CC) et des touches tenues : 8 actions molette par section (sans modificateur, Ctrl, Shift, Alt et leurs combinaisons ; Cmd / Opt sur Mac). Actions molette vers le haut / vers le bas choisies zone par zone dans une fenêtre de réglage (Pick… dans la liste d'actions, page qui suit les touches tenues, zone survolée en vert, inversion du sens, centre du zoom prioritaire sur les préférences, banques de réglages à sauver / charger). Le TCP et le clavier du piano roll restent gérés par REAPER. Nécessite SWS ; ReaImGui pour la fenêtre. Manuel : [FR](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/MousewheelBuddy/MousewheelBuddy_manuel_FR.pdf) · [EN](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/MousewheelBuddy/MousewheelBuddy_manual_EN.pdf) |
| **ReNo Mellow - Board Buddy** | Pedal board / channel strip par piste au look RM : 16 potards + 8 switches sur 2 pages (A / B) qui affichent les paramètres de plug-ins choisis, pour la dernière piste touchée. Switches : paramètre (toggle, cycle, momentané), bypass d'un FX ou action REAPER. **Rangée d'afficheurs** (RMdelta, RMprobe, RMguitartuner, réduction de gain, niveau). Blocs de 4 à afficher, cacher et placer librement. **Board global** (aucune piste touchée ou bouton GLB) : FX du master, chaîne de monitoring et actions. 27 actions isolées (Knob 01-16, Switch 01-08, A/B) à associer à un contrôleur MIDI (CC absolu avec pickup, 14 bits, relatif) ou au clavier, **Display** flottant, **contrôle web** (BoardBuddy.html, téléphone / tablette) et boards sauvegardés entre projets (board seul ou board + FX chain), aussi applicables par Strip Buddy (colonne Board). Manuel : [FR](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/BoardBuddy/BoardBuddy_manuel_FR.pdf) · [EN](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/BoardBuddy/BoardBuddy_manual_EN.pdf) |
| **ReNo Mellow - MIDI cleaner** | Nettoie les items MIDI sélectionnés : supprime SysEx, Program Change, pitch bend et tous les CC sauf CC4, CC11 et CC64, passe tout sur le canal 1 et règle le timebase sur Beats (position, length, rate) |
| **ReNo Mellow - Toolbar icons** | 160 icônes de barre d'outils au style ReNo Mellow (tuiles arrondies à 3 états : repos, survol, allumé en vert ; 100 / 150 / 200 %) : actions de l'arrangement (projet, options, marqueurs, pistes, Edit Tools, tempo), éditeur MIDI (fenêtre, notes, CC, formes de courbe), fenêtres (mixer, FX browser, media explorer, managers, routing matrix…), REABACK et 41 icônes génériques. Aucune action ajoutée. [Aperçu](ToolbarIcons/preview.png) |
| **Default 7.0 RM Orange / RM Teal** (thèmes) | Le thème Default 7.0 de REAPER aux couleurs des plug-ins ReNo Mellow : gris RM, accent orange (#FF941F) ou vert RM (#6CD9C7), potards et faders argentés, transport plat, armement rond, VU-mètres en dégradé vert / jaune (vers -18 dB) / rouge, police Arial. Chaque thème a son Theme Adjuster aux mêmes couleurs. |
| **ReNo Mellow - Toolbar icons Flat RM Orange / RM Teal** | Version plate des icônes ReNo Mellow, assortie aux thèmes RM : 160 icônes par jeu (`toolbar_icons_rmo_flat_…` orange, `toolbar_icons_rmt_flat_…` vert) ; dessin seul gris clair au repos, plus clair au survol, tuile d'accent quand allumée ; 100 / 150 / 200 %. Aucune action ajoutée. Aperçus : [orange](ToolbarIconsFlat/preview_rmo.png), [vert](ToolbarIconsFlat/preview_rmt.png) |
| **ReNo Mellow - Toolbar icons RM Orange / RM Teal** | Les icônes de barre d'outils ReNo Mellow assorties aux thèmes RM : 164 icônes par jeu (`toolbar_icons_rmo_…` orange, `toolbar_icons_rmt_…` vert), tuiles plates à 3 états, 100 / 150 / 200 %. Aucune action ajoutée. Aperçus : [orange](ToolbarIconsRMO/preview.png), [vert](ToolbarIconsRMT/preview.png) |
| **ReNo StemSplit** | Séparation de stems par IA, en local (esprit Stem Splitter de Logic Pro). Trois actions : **Stems** (voix, batterie, basse, guitare, piano, autres – 6 ou 4 stems), **Drums** (kick, snare, toms, cymbales – 4, 5 ou 6 pièces, depuis un mix complet ou une piste de batterie seule) et **Install** (installation / réparation du moteur) |

### ReNo StemSplit

Option **Quality** : *Standard* (Demucs pour tout, le plus rapide) ou *Vocals HQ* (voix séparée par BS-RoFormer, de meilleure qualité, puis le reste par Demucs ; environ deux fois plus lent).

Les stems arrivent sur de nouvelles pistes sous la piste d'origine (dossier optionnel), alignés et colorés ;
l'item d'origine peut être muté. Les WAV sont enregistrés dans le dossier `Stems` du dossier média du projet.

**Moteur (installation unique) :** nécessite **Python 3.10 à 3.13** (3.12 conseillé ; si seule la 3.14 est installée, le script l'essaie quand même).
- Windows : `py install 3.12` (Python install manager) ou `winget install Python.Python.3.12`
- macOS : installateur python.org ou `brew install python@3.12`

Au premier lancement, le bouton **Install engine** installe tout dans `Data/ReNo_StemSplit` (environ 1,5 Go,
4,5 Go avec la version GPU NVIDIA, détectée et testée automatiquement ; Apple Silicon utilisé automatiquement ; les Mac Intel ne sont pas pris en charge).
Ensuite, tout fonctionne hors ligne. Pour profiter des nouveaux modèles et corrections de la bibliothèque : action **Install** > **Update engine** (Internet nécessaire). Supprimer `Data/ReNo_StemSplit` désinstalle le moteur.
En cas d'erreur : bouton **Open log** (journaux `install.log` et `last_run.log`).

Durée pour un morceau de 4 min : 20 s à 1 min avec une carte NVIDIA ou un Mac Apple Silicon, 2 à 6 min sur processeur seul.

### ReNo Mellow - Board Buddy

- Lancer **ReNo Mellow - Board Buddy** : la fenêtre suit la **dernière piste touchée** et affiche son board (16 potards, 8 switches, pages **A / B**). Sans piste touchée, ou avec le bouton **GLOBAL**, elle affiche le **board global** (commun à tous les projets).
- **Assigner** un slot : double-clic sur un slot vide = dernier paramètre touché ; clic droit = menu (paramètre d'un FX, bypass d'un FX, action REAPER, mode du switch Toggle / Cycle / Momentary, Rename, Type value, Show FX, Clear). Sur le board global : FX du master et de la chaîne de monitoring, et pour un potard une action « tourner à droite » et une « tourner à gauche ».
- **Potards** : glisser vers le haut / le bas (Shift = fin), molette, double-clic ou Ctrl+clic = saisir une valeur. **Switches** : clic (maintenu pour un switch momentané).
- **Blocs** (bouton **Blocks**) : les potards (Knobs 1A, 1B, 2A, 2B), les switches (Switches 1, 2) et les afficheurs (Meters 1, 2) sont rangés en 8 blocs de 4, à afficher ou cacher un par un. **Arrange blocks...** ouvre une grille où on les déplace à la souris (sur un autre bloc = échange). Dispositions prêtes : Rows of 8, Wide (deux lignes, pour un docker en bas de l'écran) et Column (docker sur le côté). Dans un docker étroit, les cases se resserrent.
- **Rangée d'afficheurs** (blocs Meters 1 et 2) : gain avant / après (RMdelta), spectre, VU-mètre ou crêtes (RMprobe), accordeur (RMguitartuner 1.1 ou plus), réduction de gain de ReaComp et des plug-ins qui la transmettent à REAPER, niveau de la piste. Double-clic sur une case vide = prochain afficheur trouvé ; clic droit = Assign meter, Fill the row automatically, Style, Width, Rename, Clear ; double-clic sur un afficheur = ouvre le plug-in. Commune aux pages A et B, enregistrée avec le board, visible aussi dans le Display (pas dans la page web). RMdelta, RMprobe et RMguitartuner sont dans le dépôt [reno-mellow](https://github.com/renothestraws/reno-mellow).
- **Menu Board** : sauver le board seul ou **board + FX chain**, charger un board sauvé (sur la piste et les pistes sélectionnées ; la FX chain sauvée remplace celle des pistes), copier / coller, copier une page, vider. Boards rangés dans `Data/ReNo_BoardBuddy/boards`. Le board d'une piste est enregistré dans la piste : il suit le projet, les project templates et les track templates. Un board sauvé peut aussi être appliqué par **Strip Buddy** (colonne Board de son onglet Setup).
- **Actions isolées** : Knob 01 à 16, Switch 01 à 08, AB button (suit l'option « A/B button » : pages ou Track / Global), Toggle page AB, Toggle Track Global. À associer à un contrôleur MIDI (CC absolu 7 ou 14 bits avec pickup, encodeurs relatifs, boutons note / CC) ou au clavier. Elles n'agissent que si la fenêtre ou le Display est ouvert.
- **Display** : petite fenêtre flottante (nom de la piste, page, dernier contrôle bougé, 24 mini indicateurs). Clic sur A / B = page, clic sur TRK / GLB = board piste ou global, clic sur un mini potard / une LED = sélection, molette = règle le potard sélectionné (ou appuie sur le switch), double-clic sur une LED = appuie, double-clic ailleurs = fenêtre, clic droit = menu. Se rouvre au démarrage de REAPER s'il était ouvert ; relancer son action le ferme.
- **Contrôle web** : activer l'interface web de REAPER (Preferences > Control/OSC/web > Add > Web browser interface), puis ouvrir `http://<IP de l'ordinateur>:<port>/BoardBuddy.html` sur un téléphone ou une tablette du même réseau.
- Réglages (bouton « ... ») : taille 75 à 200 %, couleur vert / orange, bouton Arrange blocks, option du bouton A/B, pickup, pas des encodeurs, sens des encodeurs, vue et disposition du Display.
- Nécessite **ReaImGui** ; SWS conseillée (ouvrir le dossier des boards, noms des actions).

**Manuel d'utilisation :** [français (PDF)](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/BoardBuddy/BoardBuddy_manuel_FR.pdf) · [English (PDF)](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/BoardBuddy/BoardBuddy_manual_EN.pdf)

### ReNo Mellow - Chord Buddy

- Lancer **ReNo Mellow - Chord Buddy** avec un item MIDI ouvert dans l'éditeur MIDI.
- **Roue** : clic sur une case = accord inséré au curseur d'édition (longueur de la grille, ×2, ×4 ou 1 mesure ; l'item est allongé si besoin), puis le curseur passe à la fin de l'accord. Glisser ou molette sur la roue = la faire tourner : la tonalité en haut devient la tonalité active (couleurs et degrés), **Major / Minor** change les degrés affichés. L'armure de chaque tonalité (1#, 3b…) est écrite dans sa case et au centre.
- **Inversion** sur chaque case : boutons **−** / **+** de −3 à +3 (±4 pour les accords à 4 notes), clic sur le chiffre (ou clic droit) = 0. **Auto** choisit l'inversion la plus proche de l'accord précédent.
- **Centre** : octave (molette ou flèches). **Bass** ajoute la fondamentale une octave plus bas ; voicings **Close / Open / Drop 2** ; **Strum** (ms) et **Humanize** (vélocité) ; types **Triad, 7, maj7, 6, sus2, sus4, add9** ; mini clavier avec les notes de l'accord survolé.
- **Display** : petite barre sans titre qui affiche l'accord sous le curseur (suit la lecture), bouton **Open** (ouvre Chord Buddy) et **Export** des accords sélectionnés : clic = modes cochés dans Set up, clic droit = un seul mode ; clic droit sur une zone vide = Open Chord Buddy, **Dock in REAPER docker** (range le Display dans un docker de REAPER), Close. Modes : item vide avec le nom en note d'item sur la piste « Chords » (créée en haut si besoin), take marker, text event, notation event (symbole d'accord de la vue notation). Un export déjà présent au même endroit est remplacé.
- Onglet **Set up** : opacité, tailles, vélocité, remplacement des notes, avancée du curseur, orthographe des notes, numérotation des octaves, modes d'export, nom de la piste Chords, couleurs par degré, Display (ouverture au démarrage de REAPER, taille, opacité).
- Relancer une action ferme sa fenêtre. Nécessite **ReaImGui**.

**Manuel d'utilisation :** [français (PDF)](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/ChordBuddy/ChordBuddy_manuel_FR.pdf) · [English (PDF)](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/ChordBuddy/ChordBuddy_manual_EN.pdf)

### ReNo Mellow - Drum Buddy

- Lancer **ReNo Mellow - Drum Buddy** avec un item MIDI de batterie ouvert dans l'éditeur MIDI. L'action est dans les deux listes d'actions (principale et éditeur MIDI) : on peut lui donner un raccourci ou un bouton dans l'éditeur MIDI ; relancer l'action ferme la fenêtre. Trois batteurs de base sont fournis (drum map General MIDI, 16 chops chacun, les pads 17 à 24 restent libres) : **Charlie** (rock-pop, dont des chops tout au charley), **Mike** (metal : SSKK, SSSSKK, blast, double pédale…) et **Buddie** (jazz et gospel : swing, ghost notes, RLK, rudiments).
- **Un batteur par projet** : il est enregistré dans le projet et revient à l'ouverture de la session. Chaque batteur est un fichier de `Data/ReNo_DrumBuddy/drummers` (drum map, jeu, 24 chops), facile à sauvegarder ou partager.
- Onglet **Drummer** : choix du batteur (New, Duplicate, Delete, **Export** et **Import** d'un batteur dans un fichier) et ses **24 pads** : clic = chop inséré au curseur d'édition, pad vide = enregistrer le fill de l'Editor, clic droit = éditer, remplacer, renommer, vider. **Again** (dernier fill, nouvel humanize), **Vary** (même sticking, nouvelle orchestration), **Random** (nouveau fill dans le style du batteur, longueur 1 temps à 2 mesures).
- Un coup = un pas de la **grille de l'éditeur MIDI** (1/16, 1/32, triolets…) : un chop de 8 coups dure 2 temps en 1/16, 1 temps en 1/32.
- Onglet **Editor** : presets (rudiments et découpages 3+3+2, 5+5+6, Custom), groupes (en-tête : motif suivant, clic droit : taille, couper, fusionner, copier, inverser R/L), **sticking** (clic : normal > accent > ghost > kick > fla ; clic droit : main, drag) et **orchestration** (molette ou clic droit, élément par coup ou par groupe, coup silencieux). Outils **Sticking** (Random, Accent first / odd / even / beat, Ghost odd / even / offbeat) et **Orchestration** (All snare, All HH, Toms down / up, R ride / L HH, MP, Shuffle), Repeat, Insert, Save to a pad.
- Onglet **Profile** : vélocités accent / normal / ghost, flas et drags (ms), humanize, Rush / Laid back, densité (ghost notes et kicks de Random et Vary), fin de fill (kick + crash, china…), remplacement des notes, ouverture du Display au démarrage.
- Onglet **Kit** : drum map du batteur, 29 éléments (6 toms, articulations de caisse claire, charley, ride, crashes, percussions, 2 grosses caisses) : **Detect from note names** (noms de notes chargés dans l'éditeur MIDI), **Load GM**, **Learn** (touche du clavier de l'éditeur MIDI, note sélectionnée ou pad d'un contrôleur).
- **Display** : petite barre sans titre (cachée sans éditeur MIDI) : batteur, chop choisi à la molette (clic = insérer, clic droit = les 24 pads), Again, Vary, Random, Open. Taille du texte, opacité et ouverture au démarrage de REAPER réglables (clic droit sur Open, ou onglet Profile).
- Icône de barre d'outils `ReNo_DrumBuddy` (100 / 150 / 200 %), à choisir dans *Customize toolbars* ; allumée quand la fenêtre est ouverte.
- Relancer une action ferme sa fenêtre. Nécessite **ReaImGui**.

**Manuel d'utilisation :** [français (PDF)](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/DrumBuddy/DrumBuddy_manuel_FR.pdf) · [English (PDF)](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/DrumBuddy/DrumBuddy_manual_EN.pdf)

### ReNo Mellow - Grid Buddy

- Lancer **ReNo Mellow - Grid Buddy** : onglet **Grid** pour l'arrangement et l'éditeur MIDI (type, taille, snap, case **Link MIDI editor to the arrange grid**), onglet **Set up** pour le diviseur (2 par défaut : 1/8 → 1/16), les limites (ex. 1/128 et 1), « Preserve grid type per size », les boutons affichés et le Display.
- **Link MIDI editor** active l'option de REAPER « Use the same grid division in arrange view and MIDI editor » : l'éditeur MIDI suit alors la grille de l'arrangement. Sinon, la section MIDI editor règle sa propre grille.
- **Deux Displays indépendants**, petites fenêtres sans titre à placer où l'on veut :
  - **Display** (arrangement, section Main) : molette = taille (au-delà de la plus fine : 1/8T, 1/16T, 1/32T ; au-delà de la plus large : 1/2D, 1/4D, 1/8D, 1/16D, 1/32D), clic = menu (types, swing, Frame, Measure, Hide grid, Link MIDI editor, **Dock in REAPER docker** pour le ranger dans un docker de REAPER), Alt+clic = swing on/off, Alt+molette = quantité de swing (Ctrl : plus fin), icône aimant = snap (Alt+clic : snap relatif, clic droit : réglages), clic droit = fenêtre Grid Buddy.
  - **Display MIDI** (section MIDI Editor, « Grid Buddy MIDI - Display ») : la grille de l'éditeur MIDI, visible seulement quand un éditeur MIDI est ouvert ; molette = taille (au-delà de la plus fine : 1/8T, 1/16T, 1/32T ; au-delà de la plus large : 1/2D, 1/4D, 1/8D, 1/16D, 1/32D), clic = menu (types, swing, Hide grid, Link MIDI editor, **Sync to arrange view**), aimant = snap MIDI.
  - Chacun garde sa place et sa taille de texte, se rouvre au démarrage de REAPER s'il était ouvert ; relancer son action le ferme.
- **Actions isolées** (section Main, et dans la section MIDI Editor sous le nom « Grid Buddy MIDI ») : Adjust grid (mousewheel), Wider grid, Narrower grid, Toggle swing. L'action « mousewheel » est à associer à une molette (ex. Ctrl+molette) dans la liste d'actions.
- Les réglages d'Adaptive Grid / Gridbox (FeedTheCat) sont repris au premier lancement. Ne pas les faire tourner en même temps que Grid Buddy.
- Nécessite **ReaImGui** ; **js_ReaScriptAPI** est conseillée : sans elle, Alt / Ctrl + molette ou clic sur un Display ne sont vus que si le Display a le focus (cliquer dessus d'abord).

**Manuel d'utilisation :** [français (PDF)](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/GridBuddy/GridBuddy_manuel_FR.pdf) · [English (PDF)](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/GridBuddy/GridBuddy_manual_EN.pdf)

### ReNo Mellow - Mousewheel Buddy

- Dans la liste d'actions, section **Main** : assigner **ReNo Mellow - Mousewheel Buddy - Wheel** à la molette (Add… puis tourner la molette), puis, si on le souhaite, **Wheel (Ctrl)**, **Wheel (Shift)**, **Wheel (Alt)**, **Wheel (Ctrl+Shift)**, **Wheel (Ctrl+Alt)**, **Wheel (Shift+Alt)** et **Wheel (Ctrl+Shift+Alt)** en tenant les touches indiquées (Cmd / Opt sur Mac). Section **MIDI Editor** : même chose avec les actions **ReNo Mellow - Mousewheel Buddy MIDI - Wheel…**. Une combinaison non assignée garde le comportement normal de REAPER.
- **ReNo Mellow - Mousewheel Buddy** ouvre la fenêtre de réglage : onglets **Arrange** et **MIDI Editor**, une page par combinaison (Wheel, Ctrl+Wheel, Shift+Wheel…), une ligne par zone, une action pour la molette vers le haut et une pour le bas (ID tapé ou **Pick…**, **x** = ne rien faire). En tournant la molette, la page suit les touches tenues et la zone survolée s'affiche en vert. **Invert wheel direction** inverse le sens ; **Horizontal / Vertical zoom center** : centre des zooms lancés par la molette (curseur de la souris par défaut), prioritaire sur Préférences > Zoom/Scroll/Offset, rétablies juste après (« Preferences » = garder le réglage des préférences) ; **Reset this page** remet les actions de base de la page (Wheel : zoom horizontal sur la règle, défilement ailleurs ; Ctrl : zoom vertical ; Alt : défilement gauche / droite ; Ctrl+Alt : défilement haut / bas ; les autres combinaisons sont vides).
- Onglet **Banks** : **Save** enregistre toute la configuration de la molette (Arrange et MIDI Editor, les 8 combinaisons, sens et centre du zoom) sous un nom ; la liste permet de **Load** (ou double-clic) et **Delete** ; **Import file…** ajoute un fichier `.mwbank` reçu d'ailleurs, **Open folder** ouvre `Data/ReNo_MousewheelBuddy/Banks`. Les actions personnalisées et scripts (_RS…) peuvent avoir d'autres IDs sur un autre ordinateur.
- Le TCP et le clavier du piano roll ne sont pas réglables : REAPER y gère la molette lui-même.
- Au premier lancement, la fenêtre ajoute les actions MIDI dans la section MIDI Editor si elles n'y sont pas encore (installation par .ReaperPkg).

### ReNo Mellow - Tool Buddy

Anciennement **Swiss Army Knife** : au premier lancement, Tool Buddy reprend automatiquement les outils (Arrange et MIDI), l'outil actif et les réglages de Swiss Army Knife, et remplace sa ligne de réouverture des bulles dans `Scripts/__startup.lua`. Si Swiss Army Knife était installé par ReaPack, le désinstaller (Browse packages > clic droit > Uninstall), puis réassigner les raccourcis aux nouvelles actions « ReNo Mellow - Tool Buddy », « (alt) » et « (alt2) » (et leurs versions MIDI). Les presets exportés avec Swiss Army Knife s'importent tels quels.

- **Toolbox**, onglet **Tools** : clic = choisir l'outil actif (vert). Clic droit = armer son action principale,
  Shift+clic droit = armer l'action alt, Ctrl+clic droit = armer l'action alt 2 (clic droit à nouveau : désarmer).
- Onglet **Setup** : 24 emplacements, chacun avec un nom et trois actions (main, alt, alt 2), tapées (ID) ou choisies
  dans la liste d'actions (**Pick...**) ; monter, descendre, dupliquer, vider ; infobulles ; export / import de presets.
- Raccourcis à assigner, au choix : **ReNo Mellow - Tool Buddy**, **(alt)** et **(alt2)** (par exemple W, Shift+W, Ctrl+W).
  Scripts **Next tool** et **Previous tool** pour changer d'outil au clavier.
- **Display** (et **Display MIDI**) : petite bulle à placer où l'on veut qui affiche le nom de l'outil actif ;
  molette = outil précédent / suivant, double-clic = ouvrir la Toolbox, clic droit = taille du texte, **Dock in REAPER docker** (range la bulle dans un docker de REAPER), fermer.
  Une bulle ouverte se rouvre au même endroit au démarrage de REAPER (un petit bloc est ajouté à `Scripts/__startup.lua`).
- **Version éditeur MIDI** : les mêmes scripts suffixés **MIDI**, dans la section MIDI Editor de la liste d'actions,
  avec leur propre toolbox et leurs 24 outils.
- Les outils sont enregistrés pour toutes les sessions (reaper-extstate.ini, section ReNoMellow_ToolBuddy).

**Extensions :** ReaImGui (obligatoire), SWS (conseillée). REAPER 7.03 ou plus pour les infobulles.

**Manuel d'utilisation :** [français (PDF)](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/ToolBuddy/ToolBuddy_manuel_FR.pdf) · [English (PDF)](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/ToolBuddy/ToolBuddy_manual_EN.pdf)

### ReNo Mellow - Recording Buddy

- Définir une **time selection** (ou une boucle) dans l'arrangement, puis lancer **ReNo Mellow - Recording Buddy**.
- Onglet **Rec Buddy** : gros bouton Play (couleur selon lecture / enregistrement / pause, vitesse affichée), jauge
  « Pass » qui suit la progression dans la boucle (en bleu pendant le pré-roll), bouton **STOP** forcé.
- Onglet **Set up** : une ligne par passe, jouées de haut en bas.
  - **Loop** : « def » = la boucle de l'arrangement ; `[` et `]` fixent une boucle propre à la passe depuis le curseur
    d'édition (gardée en position musicale), bouton « def » pour revenir à la boucle de l'arrangement.
  - **Pre-roll** en mesures ou en ms (2 décimales) ; bouton **C** = du curseur d'édition au début de la boucle
    (ou **All pre-rolls from edit cursor** pour toutes les lignes).
  - **Rate** : vitesse de lecture, la hauteur est conservée.
  - **Mode** : **Listen** (lecture simple), **Play** (les items des pistes armées sont muets sous la boucle, le pré-roll
    reste audible, le monitoring aussi), **Record** (time selection auto punch), **Move on** (arrêt, la boucle de
    l'arrangement avance de sa propre longueur, puis pause d'au moins 0,5 s).
  - **Pause** après la passe.
- **Séquences** : charger, Save, Save as..., Delete ; **Examples** remet Default, 4 takes et Practice.
- Chaque stop sauvegarde les prises. Pendant la séquence, le script coupe le repeat, le pré-roll et le count-in de
  REAPER et active la conservation du pitch ; tout est remis comme avant à la fin.
- **Display** : petite fenêtre sans barre de titre ; double-clic = démarrer, Ctrl+Alt+double-clic = stop forcé,
  clic droit = ouvrir l'onglet Set up. Se rouvre au démarrage de REAPER (bloc ajouté à `Scripts/__startup.lua`),
  relancer le script la ferme. Case « Dock the Display in a REAPER docker » dans l'onglet Set up pour la ranger dans un docker de REAPER.
- Actions isolées : **Start-Stop** (sans fenêtre, relancer = arrêter) et **Stop**.
- Icône de barre d'outils **ReNo_RecordingBuddy** (100 / 150 / 200 %), installée avec le script : à choisir dans
  Customize toolbars pour l'action de la fenêtre principale (verte quand la fenêtre est ouverte).

**Extensions :** ReaImGui (obligatoire).

**Manuel d'utilisation :** [français (PDF)](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/RecordingBuddy/RecordingBuddy_manuel_FR.pdf) · [English (PDF)](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/RecordingBuddy/RecordingBuddy_manual_EN.pdf)

### ReNo Mellow - Strip Buddy

Anciennement **Custom Strips** : au premier lancement, Strip Buddy reprend automatiquement les strips, dossiers, exports et réglages de Custom Strips (l'ancien dossier `Data/ReNo_CustomStrips` est gardé). Si Custom Strips était installé par ReaPack, le désinstaller (Browse packages > clic droit > Uninstall) et remplacer son bouton de barre d'outils par l'action « ReNo Mellow - Strip Buddy ».

- Onglet **Strips** : clic = appliquer aux pistes sélectionnées (une seule annulation), glisser = réordonner, clic droit = appliquer seulement les tags, la couleur et l'icône (le nom de la piste et les autres réglages ne bougent pas), renommer, dupliquer, supprimer.
- **Dossiers** (liste à gauche de l'onglet Strips) : « + New folder », glisser un strip sur un dossier pour l'y ranger, clic droit sur un dossier pour le renommer ou le supprimer (ses strips repassent dans « No folder »), glisser les dossiers pour les réordonner.
- **Couleur par dossier** : clic sur le petit carré devant le nom du dossier (ou clic droit > Colour…). Les strips du dossier sans couleur propre la prennent, sur leur bouton comme sur les pistes ; une couleur donnée au strip dans Setup reste prioritaire.
- **Banques de couleurs** (bouton **Colour banks…**, onglets Strips et Setup) : charger ou sauver d'un coup les couleurs de tous les dossiers et de tous les strips. Six banques fournies : No colour, ReNo, Pastel, RM Teal, RM Orange et RM Grey (dégradés assortis aux thèmes RM). Charger une banque remplace toutes les couleurs, rien d'autre, et **met à jour les pistes du projet ouvert** qui viennent d'un strip (reconnues par le strip appliqué, le nom ou les tags ; les autres pistes ne bougent pas) ; **Undo last load** revient aux couleurs précédentes. Les dossiers et strips sont retrouvés par leur nom. Banques sauvées dans `Data/ReNo_StripBuddy/ColourBanks` (`.rncolors`).
- Onglet **Setup** : une ligne par strip, seul le nom est obligatoire. **Filtre** en haut pour cacher des lignes : un dossier (le même que dans l'onglet Strips) et un texte cherché dans le nom, le nom de piste et les tags. **Multisélection** : clic sur le numéro (#), Ctrl+clic pour ajouter / retirer, Shift+clic pour une plage ; une modification dans une ligne sélectionnée (couleur, normalisation, groupe…) s'applique à toutes les lignes sélectionnées, sauf le nom du strip. Plusieurs pistes sélectionnées avec un nom de piste : numérotation automatique (Tom 1, Tom 2...).
- Colonne **Group** (Setup) : numéro de groupe, nom et cases lead / follow. **Un seul nom par groupe**, partagé par tous les strips : choisir un groupe déjà utilisé reprend son nom et les cases du strip le plus proche au-dessus (modifiables ensuite strip par strip). La liste affiche les noms ; en gris, ceux qui viennent seulement du projet ouvert. Nom vide : celui du projet n'est pas touché.
- Colonne **Board** (Setup) : applique un board sauvegardé de **Board Buddy** aux pistes ; un board sauvé avec sa FX chain remplace les FX de la piste (y compris la FX chain du strip). Colonne grisée si Board Buddy n'est pas installé (il doit avoir été lancé au moins une fois).
- **Héritage par tag** : la couleur et l'icône données au premier strip d'un tag (ex. Kick pour [KIK]) passent aux autres strips du même tag dans le même dossier, s'ils n'en ont pas encore.
- **Display** (action « ReNo Mellow - Strip Buddy - Display ») : petite barre flottante avec un bouton **Strip Buddy** à l'image de l'icône de barre d'outils (allumé quand la fenêtre est ouverte ; un clic ouvre ou ferme Strip Buddy), Zoom / View / Scroll / Select à gauche et la liste des tags du projet à droite (All + chaque tag, à la couleur de sa première piste). Un clic sur un tag applique les options allumées : View n'affiche que les pistes du tag (dossiers parents gardés), Zoom les agrandit à la hauteur de l'arrangement, Scroll amène la première en haut (TCP) ou à gauche (mixer), Select les sélectionne. Molette sur la liste = tag suivant / précédent. Taille (10 à 36) et opacité du fond (20 à 100 %) réglables par clic droit sur la barre, qui propose aussi « Dock in REAPER docker » pour la ranger dans un docker de REAPER. Onglet **Display** de la fenêtre principale : Display View et Display Scroll (TCP / MCP / Both), taille et opacité du Display et, sous « When REAPER starts », ouverture automatique de la fenêtre Strip Buddy et / ou du Display au démarrage de REAPER. Relancer l'action ferme le Display.
- Normalisation par strip : LUFS-I, RMS, Peak ou True peak, chaque item à la cible ou tous ensemble (gain commun) ; désactivée par défaut (case non cochée), cochée elle propose -15 dBFS Peak, tous ensemble.
- **Strips de base** : 207 strips (batterie, percussions, basse, guitares, claviers, cordes, vents, cuivres, chœur, voix, mix, live, divers…) rangés en 17 dossiers, chacun avec son nom de piste, son tag ([KIK], [SNR], [VOC]…) et le tag de son dossier en tag 2 (Kick in [KIK][DRM]), créés au premier lancement ; le bouton **Load default strips** (onglet Setup) rajoute ceux qui manquent sans toucher aux autres.
- Les strips sont enregistrés dans `Data/ReNo_StripBuddy/strips.lua`.
- **Export / Import** (onglet Setup) : sauver tous les strips ou un seul dossier dans un fichier `.rnstrips` (par défaut dans `Data/ReNo_StripBuddy/Exports`), puis le recharger en ajout (dossiers de même nom fusionnés, doublons ignorés, noms de groupes déjà définis gardés) ou en remplacement. **Clear all strips** efface tous les strips (et, au choix, les dossiers) après confirmation.

**Icônes de piste :** 135 icônes `cs_tags_XXX.png` (le tag en blanc, 128 × 128), une par tag des strips de base, installées dans `Data/track_icons` ; les strips de base créés par Load default strips les utilisent (normalisation désactivée).

**Icône de barre d'outils :** `ReNo_StripBuddy.png` (style TCP, 3 états), installée avec le script dans `Data/toolbar_icons` (+ 150 / 200 %).

**Extensions :** ReaImGui (obligatoire), js_ReaScriptAPI (optionnelle : filtre des fenêtres de choix de fichiers, Zoom et Scroll précis du Display ; sans elle, le Zoom utilise SWS s'il est installé).

**Manuel d'utilisation :** [français (PDF)](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/StripBuddy/StripBuddy_manuel_FR.pdf) · [English (PDF)](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/StripBuddy/StripBuddy_manual_EN.pdf)

### ReNo Mellow - Toolbar icons

Jeu de 160 icônes `toolbar_icons_reno_<outil>.png` (90 × 30 pour les trois états ; dossiers `150` et `200` pour les écrans à haute résolution). Le paquet n'installe que les icônes dans `Data/toolbar_icons` : il n'ajoute aucune action.

- **Choisir une icône** : clic droit sur une barre d'outils > *Customize toolbar…*, sélectionner le bouton > *Icon…*.
- **Familles** : arrangement (project_settings, undo, auto_crossfade, solo_in_front, ripple_editing, metronome, razor_edit…), marqueurs (insert_marker, insert_region, renumber_markers, save_marker_set…), pistes (insert_new_track, insert_aux, insert_click_track…), Edit Tools (split_at_grid, nudge, spectral_edit, dynamic_split, crossfade_editor, phase_align, correct_clicks…), éditeur MIDI préfixées `midi_` (midi_quantize, midi_legato, midi_cc_bezier…), REABACK (`reaback_…`) et génériques (add, delete, up, down, left, right, copy, paste, play, stop, record, zoom_in…).
- **Exception** : `render_project` est un bouton large (trois fois plus large que haut).
- Aperçu de toutes les icônes : [ToolbarIcons/preview.png](ToolbarIcons/preview.png). Générateur : `ToolbarIcons/make_icons.py` (Python + Pillow).

### REABACK

- **REABACK** : fenêtre principale (liste des régions réordonnable, renumérotation des IDs, sets de régions,
  Play/Stop, Previous / Next, Live loop, Launch now, Metronome, Count-in, Smooth seek, export txt).
- **Colonne « At end »** (1.17, remplace la colonne Comment) : pour chaque chanson, ce qui se passe à la fin de la région :
  - **Stop** : la lecture s'arrête et le curseur se place au début de la chanson suivante (un Play suffit) ;
  - **Pause** N s : même chose, puis compte à rebours et relance automatique (Count-in compris s'il est allumé) ;
    Stop annule la relance, **Launch now** lance tout de suite ; avec External Synchronization, la pause attend le signal ;
  - **Continue** : enchaîne sur la chanson suivante de la liste, même si elle est ailleurs dans la timeline
    (saut sans coupure avec Smooth seek réglé sur « fin de région »).
  La chanson suivante est celle d'en dessous dans la liste (régions désactivées sautées) ; la dernière s'arrête toujours.
  Réglage par défaut : Stop. Les réglages sont enregistrés avec chaque set (*Save set*).
- **Sets** (1.18) : un set mémorise aussi quelles régions sont désactivées (Alt+clic) et les rétablit au chargement
  (les sets enregistrés avant la 1.18 sont à réenregistrer une fois).
  Depuis la 1.19, un set est enregistré en plusieurs morceaux (REAPER coupait les sets de plus de 40 régions environ,
  qui perdaient leurs dernières régions) : les sets touchés sont à réenregistrer une fois.
  Depuis la 1.21, les régions ajoutées au projet après l'enregistrement d'un set sont désactivées quand on le charge.
- **Régions filles** : case **Loop** (boucle automatique quand la lecture y entre, infinie par défaut ou de 2 à 16 tours) ;
  Live loop ou Play/Stop la libère. Le Total ajoute les pauses et les tours de boucle (« + » si une boucle est infinie).
- **Fenêtre étroite** (1.22 ; dock, écran de portable à 125-150 %) : la colonne Name garde toujours une largeur
  minimale. La colonne New ID n'apparaît que si l'ordre a changé ; si la place manque, Duration perd les millisecondes
  (visibles au survol), puis At end devient un menu compact par ligne (Stop, Pause N s, Continue ; secondes de pause
  réglées dans le menu ; No loop / Until released / N turns pour les régions filles).
- Le bouton Auto stop a disparu : REABACK gère seul l'option *stop playback at end of loop* et la remet comme avant à la fermeture.
- Actions isolées à associer à des raccourcis clavier ou MIDI : **REABACK_PlayStop**, **_Stop**, **_Previous**,
  **_Next**, **_LiveLoop**, **_LaunchNow** (pendant une pause : lance tout de suite ; à l'arrêt : joue la chanson au curseur).
- **Sélection automatique de la chanson** : au démarrage de la lecture, la région mère sous la tête de lecture
  est mise en sélection temporelle (fenêtre REABACK ouverte : quelle que soit la façon de lancer la lecture ;
  action REABACK_PlayStop : toujours). Rien ne change si la boucle est active (Live loop).
- **Reaback Set up** : raccourcis de configuration et de construction de la session, et section **Export to B.Beat**.
- **Live preferences** (bouton 10 de Reaback Set up) : applique en un clic les préférences REAPER de scène
  (projet au démarrage, template ReaBack, seeking / smooth seek, carte son ouverte, tiny fades, boutons des items, vidéo).
  *Capture my current settings* enregistre les valeurs d'un REAPER déjà réglé dans `Data/REABACK/live_prefs.txt`
  (à copier sur un autre ordinateur), *Learn* trouve un réglage non détecté, *Apply* les écrit (SWS requise) et
  *Restore* remet les anciennes valeurs. Vérifie aussi les extensions (ReaImGui, js_ReaScriptAPI, ReaPack, SWS) ;
  les réglages de la page ReaImGui se font à la main (bouton qui ouvre la page).
- **Export to B.Beat** (dans Reaback Set up) : prépare en un clic, pour chaque région mère cochée, un dossier
  `Export to BBeat/<MORCEAU>` à côté du .rpp, prêt à glisser dans le B.Beat Manager (M-Live) :
  - un WAV 24 bits par piste sélectionnée de type *Audio* (post-FX, post-fader, mono ou stéréo), nommé par sa sortie
    (`1-2-KEYS-…`, `3-GTR B-…` : sorties 1 à 16) ;
  - un click généré d'après la carte de tempo (`5-CLICK REAPER-…`, accent sur le premier temps) ;
  - un seul `.mid` : pistes de type *MIDI* fusionnées (canaux inchangés) + paroles de la piste Lyrics, lues par le
    prompteur B.Beat (temps exacts, UTF-8) ;
  - la vidéo des pistes de type *Video* rendue en MP4 avec le **preset B.Beat intégré** (H.264 10 Mbps,
    1920 × 1080, 25 fps, encodeur Windows Media), sans réglage à faire ; un autre format peut être capturé depuis
    la fenêtre Render (*Capture from Render dialog*, obligatoire sur macOS) et *Use B.Beat preset* revient au preset ;
  - une grille PDF par piste de type *PDF* (accords en mesures, parties = régions imbriquées, commentaires) et,
    au choix, une feuille de paroles PDF.
  - Templates de sortie (communs à tous les projets), boutons *Copy title* et *Open folder* pour chaque morceau.
- **Sous-titres vidéo** (boutons 17 et 18 de Reaback Set up) : *Create subtitle track* transforme les notes des items
  vides de la piste Lyrics en sous-titres incrustés dans la vidéo. Un seul Video processor, en FX de la piste
  **Subtitles** (créée en haut du projet pour passer au-dessus de la vidéo), contient tous les sous-titres (début, fin,
  lignes de texte). Recliquer après avoir modifié les paroles les reconstruit en gardant le style. *Subtitle style*
  ouvre ce Video processor : curseurs de taille, position, couleurs et fond ; police (Impact par défaut) et gras /
  italique en tête du code (Ctrl+S pour appliquer).
- **Reaback-prompter** : envoie les notes des items des pistes Lyrics (jaune), Chords (rouge) et Comment (blanc italique)
  vers la page `Reaback-prompter.html` (tablette ou téléphone ; compatible avec les anciens navigateurs Android
  comme Samsung Internet sur les vieilles tablettes).
  Dans les notes d'items, `<br/>` (ou `<br>`) marque un retour à la ligne.
  Pendant une pause entre deux chansons, la page affiche en grand le compte à rebours et le titre suivant
  (la page REABACK.html du téléphone aussi, avec le bouton Launch now et le réglage At end de chaque ligne en mode Edit).
- Nouvelle session : **File > Project templates > ReaBack**.
- Contrôle à distance : Preferences > Control/OSC/web > Add > Web browser interface, puis ouvrir
  `http://<adresse IP de l'ordinateur>:<port>/REABACK.html` (ou `/Reaback-prompter.html`).
- Icônes : clic droit sur une barre d'outils > Customize toolbar > Choose icon, puis l'icône du même nom.

**Extensions :** ReaImGui (obligatoire, via ReaPack > ReaTeam Extensions), SWS (conseillée ; requise pour Live preferences), js_ReaScriptAPI (optionnelle).

**Paquet direct :** <https://github.com/renothestraws/reno-mellow-script/raw/main/packages/REABACK.ReaperPkg>

### Thèmes Default 7.0 RM Orange et RM Teal

Le thème Default 7.0 de REAPER, recoloré et retouché dans le style des plug-ins RM (RMdrumachine, série RM1982). Deux versions identiques sauf l'accent : **RM Orange** (#FF941F) et **RM Teal** (vert RM #6CD9C7).

- **Ce qui change** : gris RM (fonds #1D1F21, cases vides #2B2B2B), accent RM sur tout ce qui était vert, potards argentés avec arc d'accent, capuchons de faders argentés, boutons du transport plats, armement des pistes rond, VU-mètres en dégradé vert → jaune (vers -18 dB) → orange → rouge, police Arial gras. Mise en page, boutons et réglages du Default 7.0 conservés.
- **Theme Adjuster** : chaque thème a le sien (actions `Default_7.0_RM_Orange_theme_adjuster` et `Default_7.0_RM_Teal_theme_adjuster`), aux mêmes couleurs. Garder le début « Default_7.0 » dans le nom du thème : l'adjuster en a besoin.
- **VU-mètres** : le dégradé est calé sur la plage de mètres par défaut de REAPER (-62 à +6 dB).
- **Installation** : ReaPack (paquets « Default 7.0 RM Orange » / « RM Teal », catégorie ThemeRM : thème + adjuster) ou fichiers directs ci-dessous.

**Manuel d'utilisation :** [français (PDF)](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/ThemeRM/ThemeRM_manuel_FR.pdf) · [English (PDF)](https://github.com/renothestraws/reno-mellow-manuals/raw/main/scripts/ThemeRM/ThemeRM_manual_EN.pdf)

### ReNo Mellow - Toolbar icons Flat RM Orange / RM Teal

Les icônes de *ReNo Mellow - Toolbar icons* en version plate, aux couleurs des thèmes RM : pas de tuile au repos (dessin gris clair), dessin plus clair au survol, tuile d'accent RM (orange #FF941F ou vert #6CD9C7, assombri sur le gris RM) avec dessin clair quand l'icône est allumée.

- Fichiers `toolbar_icons_rmo_flat_<outil>.png` et `toolbar_icons_rmt_flat_<outil>.png`, dans `Data/toolbar_icons` (+ `150`, `200`) ; ils s'installent à côté des autres jeux sans rien remplacer. Dans *Customize toolbar > Icon*, taper « flat » dans le filtre.
- Générateur : `ToolbarIconsFlat/make_flat.py` (reprend les dessins de `ToolbarIcons/make_icons.py`, Python + Pillow).

### ReNo Mellow - Toolbar icons RM Orange / RM Teal

Les mêmes outils que *ReNo Mellow - Toolbar icons* (arrangement, éditeur MIDI, REABACK, génériques) plus Grid, Strip, Recording, Tool et Drum Buddy, dessinés dans la charte des thèmes RM : tuile plate presque carrée à contour noir, gris RM au repos et au survol, accent RM avec dessin foncé quand l'icône est allumée.

- Fichiers `toolbar_icons_rmo_<outil>.png` (RM Orange) et `toolbar_icons_rmt_<outil>.png` (RM Teal), dans `Data/toolbar_icons` (+ `150`, `200`). Ils s'installent à côté des icônes `toolbar_icons_reno_` sans les remplacer.
- Générateurs : `ToolbarIconsRMO/make_icons_rmo.py`, `ToolbarIconsRMT/make_icons_rmt.py` et `convert_script_icons.py` (icônes des Buddy, Python + Pillow).

## Installation avec ReaPack (recommandé)

1. Installer ReaPack si nécessaire : <https://reapack.com>
2. Dans REAPER : **Extensions > ReaPack > Import repositories...**
3. Coller l'adresse :
   ```
   https://raw.githubusercontent.com/renothestraws/reno-mellow-script/main/index.xml
   ```
4. **Extensions > ReaPack > Browse packages**, chercher « ReNo », clic droit > Install, puis Apply.

Les mises à jour arrivent ensuite automatiquement (Extensions > ReaPack > Synchronize packages).

## Installation en un fichier (REAPER 7.86 et plus)

Le dossier `packages` contient un fichier `.ReaperPkg` par script (ReNo StemSplit, REABACK, MIDI cleaner, Strip Buddy, Tool Buddy, Recording Buddy, Grid Buddy, Chord Buddy, Drum Buddy, Mousewheel Buddy, Board Buddy, Toolbar icons, Toolbar icons RM Orange / RM Teal, Toolbar icons Flat RM Orange / RM Teal, Theme Adjusters RM Orange / RM Teal).
Télécharger le fichier, puis l'ouvrir avec REAPER : les scripts sont installés et ajoutés à la liste d'actions,
et le paquet peut être désinstallé proprement. Pas de mises à jour automatiques : pour cela, préférer ReaPack.

Tool Buddy en téléchargement direct :
<https://github.com/renothestraws/reno-mellow-script/raw/main/packages/ReNo_Mellow_Tool_Buddy.ReaperPkg>
(la version éditeur MIDI est ajoutée à la section MIDI Editor au premier lancement de la Toolbox).

Toolbar icons en téléchargement direct :
<https://github.com/renothestraws/reno-mellow-script/raw/main/packages/ReNo_Mellow_Toolbar_Icons.ReaperPkg>
(icônes seulement, aucune action).

Thèmes en téléchargement direct (glisser le fichier dans REAPER) :
<https://github.com/renothestraws/reno-mellow-script/raw/main/packages/Default_7.0_RM_Orange.ReaperThemeZip> et <https://github.com/renothestraws/reno-mellow-script/raw/main/packages/Default_7.0_RM_Teal.ReaperThemeZip>
Leurs Theme Adjusters :
<https://github.com/renothestraws/reno-mellow-script/raw/main/packages/Default_7.0_RM_Orange_Theme_Adjuster.ReaperPkg> et <https://github.com/renothestraws/reno-mellow-script/raw/main/packages/Default_7.0_RM_Teal_Theme_Adjuster.ReaperPkg>

Toolbar icons Flat RM en téléchargement direct :
<https://github.com/renothestraws/reno-mellow-script/raw/main/packages/ReNo_Mellow_Toolbar_Icons_Flat_RM_Orange.ReaperPkg> et <https://github.com/renothestraws/reno-mellow-script/raw/main/packages/ReNo_Mellow_Toolbar_Icons_Flat_RM_Teal.ReaperPkg>
(icônes seulement, aucune action).

Toolbar icons RM en téléchargement direct :
<https://github.com/renothestraws/reno-mellow-script/raw/main/packages/ReNo_Mellow_Toolbar_Icons_RM_Orange.ReaperPkg> et <https://github.com/renothestraws/reno-mellow-script/raw/main/packages/ReNo_Mellow_Toolbar_Icons_RM_Teal.ReaperPkg>
(icônes seulement, aucune action).

Strip Buddy en téléchargement direct :
<https://github.com/renothestraws/reno-mellow-script/raw/main/packages/ReNo_Mellow_Strip_Buddy.ReaperPkg>

Recording Buddy en téléchargement direct :
<https://github.com/renothestraws/reno-mellow-script/raw/main/packages/ReNo_Mellow_Recording_Buddy.ReaperPkg>

Grid Buddy en téléchargement direct :
<https://github.com/renothestraws/reno-mellow-script/raw/main/packages/ReNo_Mellow_Grid_Buddy.ReaperPkg>
(les actions de l'éditeur MIDI sont ajoutées à la section MIDI Editor au premier lancement de Grid Buddy).

Chord Buddy en téléchargement direct :
<https://github.com/renothestraws/reno-mellow-script/raw/main/packages/ReNo_Mellow_Chord_Buddy.ReaperPkg>

Drum Buddy en téléchargement direct :
<https://github.com/renothestraws/reno-mellow-script/raw/main/packages/ReNo_Mellow_Drum_Buddy.ReaperPkg>

Mousewheel Buddy en téléchargement direct :
https://github.com/renothestraws/reno-mellow-script/raw/main/packages/ReNo_Mellow_Mousewheel_Buddy.ReaperPkg

Board Buddy en téléchargement direct :
<https://github.com/renothestraws/reno-mellow-script/raw/main/packages/ReNo_Mellow_Board_Buddy.ReaperPkg>
(installe aussi la page web `BoardBuddy.html` et l'icône de barre d'outils `ReNo_BoardBuddy`).

## Installation manuelle

**REABACK** : télécharger le dossier `REABACK`, puis charger et lancer `REABACK_Install.lua` depuis la liste d'actions
(Actions > Show action list > New action > Load ReaScript) : il copie les scripts, les pages web, le template et les icônes.

**MIDI cleaner** : copier `MIDI/ReNo Mellow - MIDI cleaner.lua` dans le dossier `Scripts` de REAPER, puis le charger dans la liste d'actions.

**Tool Buddy** : copier le dossier `ToolBuddy` dans le dossier `Scripts` de REAPER, puis charger et lancer
`ReNo Mellow - Tool Buddy - Toolbox.lua` : elle ajoute toutes les autres actions (Main et MIDI Editor).

**Recording Buddy** : copier le dossier `RecordingBuddy` dans le dossier `Scripts` de REAPER, puis charger et lancer
`ReNo Mellow - Recording Buddy.lua` : il ajoute les actions Display, Start-Stop et Stop. Pour l'icône, copier le contenu
de `RecordingBuddy/Data/toolbar_icons` dans `Data/toolbar_icons` de REAPER.

**Grid Buddy** : copier le dossier `GridBuddy` dans le dossier `Scripts` de REAPER, puis charger et lancer
`ReNo Mellow - Grid Buddy.lua` : il ajoute les deux Displays et toutes les actions (Main et MIDI Editor).

**Chord Buddy** : copier le dossier `ChordBuddy` dans le dossier `Scripts` de REAPER, puis charger
`ReNo Mellow - Chord Buddy.lua` et `ReNo Mellow - Chord Buddy - Display.lua` dans la liste d'actions.

**Drum Buddy** : copier le dossier `DrumBuddy` dans le dossier `Scripts` de REAPER (sans son sous-dossier `Data`), puis charger
`ReNo Mellow - Drum Buddy.lua` et `ReNo Mellow - Drum Buddy - Display.lua` dans la liste d'actions
(Drum Buddy s'ajoute lui-même à la liste de l'éditeur MIDI au premier lancement) ; copier le contenu
de `DrumBuddy/Data/toolbar_icons` dans `Data/toolbar_icons` de REAPER.

**Board Buddy** : copier le dossier `BoardBuddy` dans le dossier `Scripts` de REAPER (sans ses sous-dossiers `Data` et `reaper_www_root`), puis charger dans la liste d'actions `ReNo Mellow - Board Buddy.lua`, `ReNo Mellow - Board Buddy - Display.lua` et les actions Knob / Switch / AB voulues (sélection multiple possible) ; copier `BoardBuddy/reaper_www_root/BoardBuddy.html` dans `reaper_www_root` et le contenu de `BoardBuddy/Data/toolbar_icons` dans `Data/toolbar_icons`.

**Strip Buddy** : copier `StripBuddy/ReNo Mellow - Strip Buddy.lua` dans le dossier `Scripts` de REAPER, puis le charger dans la liste d'actions.

**ReNo StemSplit** : copier le dossier `StemSplit` dans le dossier `Scripts` de REAPER
(Options > Show REAPER resource path), puis charger ses actions dans la liste d'actions
(Actions > Show action list > New action > Load ReaScript).

**Mousewheel Buddy** : copier le dossier `MousewheelBuddy` dans le dossier `Scripts` de REAPER, puis charger
`ReNo Mellow - Mousewheel Buddy.lua` et les actions `ReNo Mellow - Mousewheel Buddy - Wheel….lua` voulues dans la section Main ; la fenêtre ajoute les actions MIDI.

**Thèmes RM** : copier `ThemeRM/Default_7.0_RM_Orange.ReaperThemeZip` (ou `RM_Teal`) dans le dossier `ColorThemes` de REAPER ; pour l'adjuster, copier le script `Default_7.0_RM_…_theme_adjuster.lua` et son dossier d'images `RM_…_theme_adjuster_images` ensemble dans `Scripts`, puis charger le script.

**Toolbar icons Flat RM** : copier le contenu de `ToolbarIconsFlat/Data/toolbar_icons` dans `Data/toolbar_icons` de REAPER.

**Toolbar icons RM** : copier le contenu de `ToolbarIconsRMO/Data/toolbar_icons` (ou `ToolbarIconsRMT`) dans `Data/toolbar_icons` de REAPER.

## Licence

Gratuit pour tout usage, y compris commercial.

**ReNo StemSplit** s'appuie sur [python-audio-separator](https://github.com/nomadkaraoke/python-audio-separator),
Demucs v4 (Meta Research, licence MIT) et le modèle DrumSep MDX23C d'aufr33 et jarredou. Les modèles sont téléchargés
depuis leurs sources d'origine et restent la propriété de leurs auteurs.
**Thèmes RM** : dérivés du thème Default 7.0 de Cockos ; les Theme Adjusters RM sont des versions modifiées du Default 7.0 Theme Adjuster de Cockos (licence LGPL v2 ou ultérieure, mention conservée dans les scripts).
**Grid Buddy** reprend du code de Gridbox et d'Adaptive Grid d'Ilias-Timon Poulakis (FeedTheCat), sous licence MIT.

Logic Pro et Stem Splitter sont des marques d'Apple ; ReNo n'est affilié à aucune de ces marques.
