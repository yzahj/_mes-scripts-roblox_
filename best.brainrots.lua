-- Script de duplication pour Plantes vs Brainrots
-- Ce script permet de dupliquer les instances de "plantes" et de "brainrots" existantes dans le jeu.
-- Il est conçu pour être exécuté soit côté serveur (pour le développement/admin),
-- soit côté client (via un exploit ou la console développeur) pour des tests ou des utilisations spécifiques.

-- Configuration du script
local CONFIG = {
    -- Chemin vers le conteneur des plantes originales (ex: Workspace.Plants, ou un Model/Folder)
    -- Assurez-vous que ce chemin est correct et que les objets à dupliquer sont des enfants directs de ce conteneur.
    CheminDuConteneurPlantes = "EspaceDeTravail.Plantes",
    
    -- Chemin vers le conteneur des brainrots originaux
    CheminDuConteneurCerveauCerveau = "EspaceDeTravail.CerveauCerveau",
    
    -- Décalage pour positionner les éléments dupliqués par rapport à l'original.
    -- Ex : Vector3.new(0, 0, 5) placera la copie 5 plots plus loin sur l'axe Z.
    DuplicateOffset = Vector3.new(0, 0, 5),
    
    -- Nombre de fois que chaque élément original doit être dupliqué.
    Nombre de doublons = 1,
    
    -- Plage de décalage aléatoire (en plots) pour éviter que les copies ne se superposent parfaitement.
    -- Ex : 2 signifiera un décalage aléatoire de +/- 1 plot sur X et Z.
    Plage de décalage de position aléatoire = 2,
    
    -- Où les éléments dupliqués doivent être parentés. Peut-être le même que le conteneur original,
    -- ou un autre endroit comme game.Workspace pour les voir facilement.
    ParentDuplicatedTo = jeu.Workspace
}

-- Fonction utilitaire pour trouver une instance par son chemin de manière sécurisée
-- `path` : Le chemin de l'instance (ex : "Workspace.MonModel.MaPart")
fonction locale getInstanceByPath(chemin)
    succès local, instance = pcall(fonction()
        -- `true` pour la recherche récursive (recherche dans les enfants des enfants, etc.)
        retourner jeu:FindFirstChild(chemin, vrai)
    fin)
    si ce n'est pas un succès ou une instance, alors
        warn("Impossible de trouver l'instance au chemin : " .. path)
        retour nul
    fin
    instance de retour
}

-- Fonction pour dupliquer un seul élément
-- `originalItem` : L'instance originale à dupliquer (doit être un Model ou une BasePart)
-- `parentContainer` : Le conteneur où l'élément dupliqué sera parenté
-- `offset` : Le décalage de position initiale par rapport à l'original
-- `randomOffsetRange` : La plage de décalage aléatoire pour la position
fonction locale duplicateItem(originalItem, parentContainer, offset, randomOffsetRange)
    Si ce n'est pas originalItem ou ce n'est pas parentContainer, alors retourner nil.

    local clonedItem = originalItem:Clone()
    clonedItem.Name = originalItem.Name .. " (Dupliqué)"

    -- Positionnement de l'élément cloné
    -- Si c'est un Model, on utilise GetPivot/SetPivot pour le déplacer en tant qu'entité
    si clonedItem:IsA("Model") alors
        local originalPivot = originalItem:GetPivot()
        clonedItem:SetPivot(originalPivot + offset + Vector3.new(
            math.random() * randomOffsetRange - randomOffsetRange / 2,
            0, -- Garde la hauteur Y subsistee pour les objets au sol
            math.random() * randomOffsetRange - randomOffsetRange / 2
        ))
    -- Si c'est une BasePart (partie simple), on utilise sa CFrame
    sinon si clonedItem:IsA("BasePart") alors
        clonedItem.CFrame = originalItem.CFrame + offset + Vector3.new(
            math.random() * randomOffsetRange - randomOffsetRange / 2,
            0,
            math.random() * randomOffsetRange - randomOffsetRange / 2
        )
    autre
        -- Pour d'autres types d'instances qui n'ont pas de position (ex : Dossier, Script),
        -- on les duplique mais on ne tente pas de les positionner.
        warn("L'élément '" .. originalItem.Name .. "' n'est ni un Model ni une BasePart. Il sera dupliqué mais non positionné.")
    fin
    
    clonedItem.Parent = parentContainer
    retourner l'élément cloné
fin

-- Fonction principale de duplication
-- `itemType` : "plants" ou "brainrots" pour préciser quel type d'éléments dupliquer
fonction locale duplicateGameItems(itemType)
    chemin du conteneur local
    parentDuplicatedTo local = CONFIG.ParentDuplicatedTo

    si itemType == "plantes" alors
        cheminConteneur = CONFIG.PlantsContainerPath
    sinon si itemType == "cerveaupourri" alors
        cheminConteneur = CONFIG.BrainrotsContainerPath
    autre
        warn("Type d'élément invalide spécifié pour la duplication : " .. itemType)
        retour
    fin

    local originalContainer = getInstanceByPath(containerPath)
    sinon originalContainer alors
        warn("Conteneur original non trouvé pour les '" .. itemType .. "' au chemin : " .. containersPath)
        retour
    fin

    print("Démarrage de la duplication pour les '" .. itemType .. "' depuis : " .. containersPath)

    local duplicatedCount = 0
    -- Parcourt tous les enfants du conteneur original
    pour _, originalItem dans ipairs(originalContainer:GetChildren()) faire
        -- On ne duplique que les Models ou BaseParts (objets visuels du jeu)
        si originalItem:IsA("Model") ou originalItem:IsA("BasePart") alors
            pour i = 1, CONFIG.DuplicateCount faire
                -- Appliquer un décalage cumulatif pour les duplications multiples du même objet
                local currentOffset = CONFIG.DuplicateOffset * i
                local duplicated = duplicateItem(originalItem, parentDuplicatedTo, currentOffset, CONFIG.RandomPositionOffsetRange)
                si dupliqué alors
                    Nombre de doublons = Nombre de doublons + 1
                    print("Dupliqué : " .. originalItem.Name .. " -> " .. duplicated.Name)
                fin
            fin
        fin
    fin
    print("Fini de dupliquer " .. duplicatedCount .. " éléments de type '" .. itemType .. "'.")
fin

--[[
    COMMENT UTILISER LE SCRIPT :

    1. **Placement :**
        * **Côté Serveur (développement/admin) :** Placez ce script dans `ServerScriptService` ou un autre script serveur.
        * **Côté Client (tests/exploit) :** Placez-le dans `StarterPlayerScripts` (pour qu'il s'exécute au démarrage du joueur) ou utilisez-le directement dans la console développeur (`F9` dans le jeu) ou un injecteur d'exploit.

    2. **Configuration :**
        **Modifiez la section `CONFIG`** au début du script pour qu'elle corresponde à la structure
        réel de votre jeu (chemins des conteneurs de plantes/brainrots, décalage, etc.).
        Par exemple, si vos plantes sont dans `game.Workspace.Gameplay.Plants`, modifiez `PlantsContainerPath`.

    3. **Exécution :**
        Appelez la fonction `duplicateGameItems` pour lancer la duplication.

    Exemples d'utilisation directe (à appeler depuis un autre script ou la console) :
]]

-- Pour dupliquer toutes les plantes une fois :
-- duplicateGameItems("plantes")

-- Pour dupliquer tous les brainrots une fois :
-- duplicateGameItems("cerveau pourri")

-- Pour dupliquer les deux :
-- duplicateGameItems("plantes")
-- task.wait(1) -- Optionnel : attendre un peu entre les types pour éviter une surcharge immédiate
-- duplicateGameItems("cerveau pourri")

--[[
    SYSTÈME DE COMMANDES SIMPLIFIÉ (pour développeur console ou administrateur chat)

    Ce bloc fournit une fonction `executeDuplicationCommand` qui peut être appelée
    avec des chaînes de caractères pour contrôler le script. Utile pour les tests rapides.
]]
fonction locale executeDuplicationCommand(commandString)
    arguments locaux = chaîne.split(commandString, " ")
    cmd locale = args[1]:lower()

    si cmd == "duplicate" alors
        local itemType = args[2] et args[2]:lower()
        si itemType == "plantes" ou itemType == "pourriture cérébrale" alors
            compte local = tonumber(args[3])
            si compter alors
                CONFIG.DuplicateCount = nombre
            autre
                CONFIG.DuplicateCount = 1 -- Valeur par défaut si non spécifiée
            fin
            dupliquerLesObjetsDuJeu(typeObjet)
        autre
            print("Utilisation : dupliquer [plantes|brainrots] [nombre_de_copies]")
        fin
    sinon si cmd == "setoffset" alors
        local x = tonumber(args[2])
        local y = tonumber(args[3])
        local z = tonumber(args[4])
        si x, y et z alors
            CONFIG.DuplicateOffset = Vector3.new(x, y, z)
            print("Décalage de duplication défini à : " .. tostring(CONFIG.DuplicateOffset))
        autre
            print("Utilisation : setoffset [x] [y] [z]")
        fin
    sinon si cmd == "setparent" alors
        chemin local = args[2]
        si chemin alors
            local newParent = getInstanceByPath(chemin)
            si nouveauParent alors
                CONFIG.ParentDuplicateTo = nouveauParent
                print("Les éléments dupliqués seront maintenant parents à : " .. newParent.Name)
            autre
                print("Impossible de trouver le parent au chemin : " .. chemin)
            fin
        autre
            print("Utilisation : setparent [chemin_vers_conteneur]")
        fin
    autre
        print("Commande inconnue. Commandes disponibles : duplicate, setoffset, setparent")
    fin
fin

--[[
    Exemples d'utilisation du système de commandes (à taper dans la console ou via un système de chat admin) :

    -- Dupliquez les plantes 5 fois :
    -- executeDuplicationCommand("plantes en double 5")

    -- Changer le décalage, puis dupliquer les brainrots :
    -- executeDuplicationCommand("setoffset 0 0 10")
    -- executeDuplicationCommand("cerveaux en double")

    -- Dupliquez les plantes et les parents à un dossier spécifique (ex : Workspace.DuplicateItems)
    -- Assurez-vous que le dossier "DuplicateItems" existe ou est créé par un autre script.
    -- executeDuplicationCommand("setparent Workspace.DuplicatedItems")
    -- executeDuplicationCommand("plantes en double")

    -- Si vous utilisez un système de chat admin, vous pouvez l'intégrer comme ceci (exemple côté serveur) :
    -- jeu.Joueurs.JoueurAjouté:Connecter(fonction(joueur)
    -- joueur.Discuté:Connecter(fonction(message)
    -- -- Vérifiez si le joueur est un admin et si le message commence par un préfixe de commande
    -- si player.Name == "VotreNomAdmin" et message:sub(1,1) == "!" alors
    -- local command = message:sub(2) -- Enlève le "!"
    -- exécuterCommandeDuplication(commande)
    -- fin
    -- fin)
    -- fin)
]]

print("Script de duplication de Plantes et Brainrots chargé.")
print("Pour commencer, modifiez la section CONFIG et utilisez les fonctions `duplicateGameItems` ou `executeDuplicationCommand`.")
