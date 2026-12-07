
<p align="center">
  <a href="https://github.com/SoLoupever/ViewerLog"><img src="https://media.forgecdn.net/attachments/description/1566052/description_125fe186-3581-4ec5-8929-15b5d8f93f4e.png" width="32%" alt="GitHub"></a>
  <a href="https://www.curseforge.com/wow/addons/viewerlog"><img src="https://media.forgecdn.net/attachments/description/1566052/description_0b78121a-a325-47da-8ef4-f0f56cfeb301.png" width="32%" alt="CurseForge"></a>
  <a href="https://discord.gg/2gfEKGAT46"><img src="https://media.forgecdn.net/attachments/description/1566052/description_bd3989f6-7dba-43f8-b3ee-89a50a275c41.png" width="32%" alt="Discord"></a>
</p>

***
[![GitHub](https://media.forgecdn.net/attachments/description/1566052/description_125fe186-3581-4ec5-8929-15b5d8f93f4e.png)](https://github.com/SoLoupever/ViewerLog) [![CurseForge](https://media.forgecdn.net/attachments/description/1566052/description_0b78121a-a325-47da-8ef4-f0f56cfeb301.png)](https://www.curseforge.com/wow/addons/viewerlog) [![Discord](https://media.forgecdn.net/attachments/description/1566052/description_bd3989f6-7dba-43f8-b3ee-89a50a275c41.png)](https://discord.gg/2gfEKGAT46)

***

![ViewerLog](https://media.forgecdn.net/attachments/description/1566052/description_120e9489-8569-43f5-8e00-fba21663a50c.png)

# ViewerLog – The Core of Your WoW Data Ecosystem

**ViewerLog** is more than an inventory tracking addon. It is the foundation of an addon ecosystem designed to collect, centralize, and share character data across your entire World of Warcraft account.

It tracks a wide range of information, from inventory and equipment to reputations, professions, recipes, currencies, and more.

ViewerLog is also the core behind **AltViewerLog, BagViewerLog, and ProfessionViewerLog**, providing them with a shared data foundation through its modular architecture and API.

![ViewerLog](https://media.forgecdn.net/attachments/description/1566052/description_119b078a-daee-44c8-8e88-12c9c11351bf.png)

## What Does ViewerLog Track?

### Inventory & Storage

- Items stored in every character's bags and banks.
- Items stored in the Warband Bank.
- Items stored in tracked guild banks.
- Items listed on the Auction House.
- Items received and stored in your mailbox.
- Account-wide item and storage information.

### Character Information

- Character equipment and gear.
- Playtime for each character.
- Character reputations.
- Currency information.
- Character reminders, events, and mail-related information.

### Professions & Recipes

- Profession information for every character.
- Profession data across all supported expansions.
- Recipes collected and organized by expansion.
- Housing recipes and decorations, including manually added recipes.

All this information is collected and made available to the addons that need it.

![ViewerLog](https://media.forgecdn.net/attachments/description/1566052/description_49b82ac3-60f9-46be-9297-3b7c4c9defca.png)

# A Modular Addon Ecosystem

ViewerLog is divided into independent modules. This allows other addons to install only the dependencies they actually need, without requiring the entire ecosystem.

### ViewerLog-Inventory

<table>
<tr>
<td width="200" align="center" valign="middle">
<a href="https://www.curseforge.com/wow/addons/viewerlog-inventory">
<img src="https://media.forgecdn.net/attachments/description/1566052/description_b10a17fb-544a-4e37-835d-ee61ec5a50a2.png" width="180">
</a>
</td>
<td valign="middle">

**Dependencies:**

- ViewerLog_Items
- ViewerLog_Guild
- ViewerLog_Monnaie
- ViewerLog_Tooltip

Handles item scanning, inventory and storage information, guild bank data, currencies, and tooltip integration.

It provides the data and functionality needed to track items across your characters and display that information directly in tooltips.

[View ViewerLog-Inventory on CurseForge](https://www.curseforge.com/wow/addons/viewerlog-inventory)

</td>
</tr>
</table>

### ViewerLog-Character

<table>
<tr>
<td width="200" align="center" valign="middle">
<a href="https://www.curseforge.com/wow/addons/viewerlog-character">
<img src="https://media.forgecdn.net/attachments/description/1566052/description_6401afdf-a4fb-48c5-8b43-8967f506e15c.png" width="180">
</a>
</td>
<td valign="middle">

**Dependencies:**

- ViewerLog_CharState
- ViewerLog_Reminder
- ViewerLog_Reput

Handles character-related information, including:

- Character equipment and gear.
- Character playtime.
- Reputations.
- Reminders and calendar events.
- Mail-related information.

[View ViewerLog-Character on CurseForge](https://www.curseforge.com/wow/addons/viewerlog-character)

</td>
</tr>
</table>

### ViewerLog-Professions

<table>
<tr>
<td width="200" align="center" valign="middle">
<a href="https://www.curseforge.com/wow/addons/viewerlog-professions">
<img src="https://media.forgecdn.net/attachments/description/1566052/description_5e9312f0-4cf6-4eb9-863b-2dfc72f0f0b3.png" width="180">
</a>
</td>
<td valign="middle">

**Dependencies:**

- ViewerLog_Professions
- ViewerLog_Recette
- ViewerLog_Housing

Handles profession and recipe data across all supported expansions.

It includes profession scanning for every character, recipe collection and organization by expansion, as well as housing recipes and decorations.

[View ViewerLog-Professions on CurseForge](https://www.curseforge.com/wow/addons/viewerlog-professions)

</td>
</tr>
</table>

**You don't need to install every module.** Simply install the dependencies required by the features or addons you want to use.

![ViewerLog](https://media.forgecdn.net/attachments/description/1566052/description_43f8d2e0-cec9-4acd-a41b-93795fb9a79a.png)

# Developer API – Build on ViewerLog

**ViewerLog is designed to be more than a standalone addon. It is also a data platform for other developers.**

An API is included directly in the ViewerLog addon, allowing developers to connect their own addons to the existing data infrastructure.

Instead of implementing their own scanning and data collection systems, developers can use ViewerLog as their data source and build new features on top of it.

### Getting Started

- The API file is included directly in ViewerLog.
- Connect your addon to the ViewerLog API.
- Add only the module dependencies your addon requires.
- Access the available data without having to recreate the entire scanning infrastructure.

Whether you're developing an inventory tool, a character manager, a profession addon, or something entirely different, ViewerLog provides the foundation.

**ViewerLog is the core. Your addon decides what to do with the data.**

***

![ViewerLog](https://media.forgecdn.net/attachments/description/1566052/description_120e9489-8569-43f5-8e00-fba21663a50c.png)

# ViewerLog – Le cœur de votre écosystème de données WoW

**ViewerLog** est bien plus qu'un addon de suivi d'inventaire. Il constitue la base d'un écosystème d'addons conçu pour collecter, centraliser et partager les données de vos personnages à travers l'ensemble de votre compte World of Warcraft.

Il permet de suivre une grande quantité d'informations : inventaires, équipements, réputations, métiers, recettes, monnaies et bien plus encore.

ViewerLog est également le cœur des addons **AltViewerLog, BagViewerLog et ProfessionViewerLog**, auxquels il fournit une base de données commune grâce à son architecture modulaire et à son API.

![ViewerLog](https://media.forgecdn.net/attachments/description/1566052/description_119b078a-daee-44c8-8e88-12c9c11351bf.png)

## Que permet de suivre ViewerLog ?

### Inventaire et stockage

- Objets présents dans les sacs et banques de chaque personnage.
- Objets stockés dans la banque de bataillon.
- Objets stockés dans les banques de guilde suivies.
- Objets mis en vente à l'hôtel des ventes.
- Objets reçus et stockés dans la boîte aux lettres.
- Informations globales sur les objets et leur stockage à l'échelle du compte.

### Informations des personnages

- Équipement et stuff de chaque personnage.
- Temps de jeu de chaque personnage.
- Réputations de chaque personnage.
- Informations sur les monnaies.
- Rappels, événements du calendrier et informations liées aux courriers.

### Métiers et recettes

- Informations sur les métiers de chaque personnage.
- Données des métiers de toutes les extensions prises en charge.
- Recettes collectées et classées par extension.
- Recettes et décorations de Housing, y compris les recettes ajoutées manuellement.

Toutes ces informations sont collectées et mises à disposition des addons qui en ont besoin.

![ViewerLog](https://media.forgecdn.net/attachments/description/1566052/description_49b82ac3-60f9-46be-9297-3b7c4c9defca.png)

# Un écosystème d'addons modulaire

ViewerLog est organisé en plusieurs modules indépendants. Cette architecture permet aux autres addons d'installer uniquement les dépendances dont ils ont réellement besoin, sans devoir installer l'intégralité de l'écosystème.

### ViewerLog-Inventory

<table>
<tr>
<td width="200" align="center" valign="middle">
<a href="https://www.curseforge.com/wow/addons/viewerlog-inventory">
<img src="https://media.forgecdn.net/attachments/description/1566052/description_b10a17fb-544a-4e37-835d-ee61ec5a50a2.png" width="180">
</a>
</td>
<td valign="middle">

**Dépendances :**

- ViewerLog_Items
- ViewerLog_Guild
- ViewerLog_Monnaie
- ViewerLog_Tooltip

Gère le scan des objets, les informations d'inventaire et de stockage, les données des banques de guilde, les monnaies ainsi que l'intégration aux infobulles.

Il fournit les données et fonctionnalités nécessaires au suivi des objets de vos personnages et à leur affichage directement dans les infobulles.

[Voir ViewerLog-Inventory sur CurseForge](https://www.curseforge.com/wow/addons/viewerlog-inventory)

</td>
</tr>
</table>

### ViewerLog-Character

<table>
<tr>
<td width="200" align="center" valign="middle">
<a href="https://www.curseforge.com/wow/addons/viewerlog-character">
<img src="https://media.forgecdn.net/attachments/description/1566052/description_6401afdf-a4fb-48c5-8b43-8967f506e15c.png" width="180">
</a>
</td>
<td valign="middle">

**Dépendances :**

- ViewerLog_CharState
- ViewerLog_Reminder
- ViewerLog_Reput

Gère les informations liées aux personnages, notamment :

- L'équipement et le stuff des personnages.
- Le temps de jeu.
- Les réputations.
- Les rappels et événements du calendrier.
- Les informations liées aux courriers.

[Voir ViewerLog-Character sur CurseForge](https://www.curseforge.com/wow/addons/viewerlog-character)

</td>
</tr>
</table>

### ViewerLog-Professions

<table>
<tr>
<td width="200" align="center" valign="middle">
<a href="https://www.curseforge.com/wow/addons/viewerlog-professions">
<img src="https://media.forgecdn.net/attachments/description/1566052/description_5e9312f0-4cf6-4eb9-863b-2dfc72f0f0b3.png" width="180">
</a>
</td>
<td valign="middle">

**Dépendances :**

- ViewerLog_Professions
- ViewerLog_Recette
- ViewerLog_Housing

Gère les données des métiers et des recettes de toutes les extensions prises en charge.

Il comprend le scan des métiers de chaque personnage, la collecte et le classement des recettes par extension, ainsi que les recettes et décorations de Housing.

[Voir ViewerLog-Professions sur CurseForge](https://www.curseforge.com/wow/addons/viewerlog-professions)

</td>
</tr>
</table>

**Vous n'avez pas besoin d'installer tous les modules.** Installez simplement les dépendances nécessaires aux fonctionnalités ou aux addons que vous souhaitez utiliser.

![ViewerLog](https://media.forgecdn.net/attachments/description/1566052/description_43f8d2e0-cec9-4acd-a41b-93795fb9a79a.png)

# API Développeur – Construisez avec ViewerLog

**ViewerLog n'est pas uniquement un addon autonome. C'est également une plateforme de données destinée aux autres développeurs.**

Un fichier API est directement intégré à ViewerLog. Il permet aux développeurs de connecter leurs propres addons à l'infrastructure de collecte et de centralisation des données déjà existante.

Plutôt que de développer leur propre système de scan et de collecte, les développeurs peuvent utiliser ViewerLog comme source de données et construire leurs fonctionnalités par-dessus.

### Pour commencer

- Le fichier API est directement inclus dans ViewerLog.
- Connectez votre addon à l'API ViewerLog.
- Ajoutez uniquement les dépendances des modules dont votre addon a besoin.
- Accédez aux données disponibles sans avoir à recréer toute l'infrastructure de scan.

Que vous développiez un outil d'inventaire, un gestionnaire de personnages, un addon de métiers ou un projet complètement différent, ViewerLog vous fournit les fondations nécessaires.

**ViewerLog est le cœur. Votre addon décide quoi faire des données.**
