# AgentRegistryInventory

AgentRegistryInventory est un outil PowerShell en lecture seule qui interroge le registre des agents de Microsoft Graph puis liste les agents que votre locataire expose. Il sert a amorcer une revue de gouvernance des agents Copilot Studio sans rien modifier dans le locataire.

## Pourquoi maintenant

Un agent Copilot Studio peut recevoir un compte d'utilisateur agent avec son propre profil dans l'annuaire. Pour l'equipe TI c'est un nouvel acteur dont l'acces et l'usage doivent etre gouvernes. Les agents Copilot Studio apparaissent dans le registre des agents du centre d'administration Microsoft 365 a cote des agents Microsoft et non-Microsoft. Un inventaire regulier aide a reperer un agent de trop ou un proprietaire manquant avant que l'ecart devienne un probleme operationnel. L'API d'exportation des interactions (getAllEnterpriseInteractions) n'inclut pas les agents Copilot Studio selon Microsoft Learn, donc un inventaire du registre comble une partie de cet angle mort.

## Prerequis

- PowerShell 5.1 ou une version plus recente.
- Le module Microsoft.Graph.Authentication (pour Connect-MgGraph et Invoke-MgGraphRequest).
- Le role AI Administrator sur le locataire.
- La permission Microsoft Graph CopilotPackages.Read.All accordee lors de la connexion.
- Une licence Microsoft Agent 365 sur le locataire. L'API de gestion des packages l'exige.

## Installation

1. Installez le module requis si ce n'est pas deja fait.

       Install-Module Microsoft.Graph.Authentication -Scope CurrentUser

2. Clonez ou telechargez ce depot.

3. Importez le module depuis le dossier du depot.

       Import-Module ./AgentRegistryInventory.psd1

## Exemples d'utilisation

Lister les agents du registre apres une connexion interactive.

    Get-AgentRegistryInventory

Afficher la progression puis presenter les agents en table.

    Get-AgentRegistryInventory -Verbose | Format-Table

Reutiliser une session Microsoft Graph deja ouverte.

    Connect-MgGraph -Scopes "CopilotPackages.Read.All"
    Get-AgentRegistryInventory -SkipConnect

Produire un rapport HTML simple a partir de l'inventaire.

    Get-AgentRegistryInventory | Export-AgentRegistryInventoryReport -Path ./inventaire-agents.html

## Exemple de sortie

L'exemple ci-dessous est fictif puis sert seulement d'illustration. Les noms de champs reels sont ceux que Microsoft Graph renvoie pour votre locataire. Ne traitez pas ces valeurs comme un schema officiel.

    Id              : 11111111-1111-1111-1111-111111111111
    DisplayName     : Agent RH interne (valeur fictive)
    PublishingState : published (valeur fictive)
    Owner           : (vide dans cet exemple fictif)

    Id              : 22222222-2222-2222-2222-222222222222
    DisplayName     : Assistant finance (valeur fictive)
    PublishingState : draft (valeur fictive)
    Owner           : equipe-finance (valeur fictive)

Regardez surtout les agents que vous ne reconnaissez pas puis leur etat de publication. Un agent sans proprietaire clair demande une autre reponse qu'un agent dont les permissions ont enfle.

## Limites connues

- L'API du registre des agents est en preversion. Les champs retournes puis le comportement peuvent changer.
- L'outil est en lecture seule. Il n'applique aucune modification puis ne corrige aucun ecart.
- La couverture varie selon l'agent, son etat de publication puis le type d'outil. Verifiez toujours ce qui s'applique a votre locataire.
- L'API de gestion des packages exige une licence Microsoft Agent 365.
- L'inventaire du registre ne remplace pas les controles de Microsoft Entra, Microsoft Purview, Microsoft Defender ou le centre d'administration Power Platform.

## Article puis sources

- Article qui accompagne cet outil : https://trivium365.com/blog/gouverner-agent-copilot-studio-consoles-administration/
- Billet Copilot Studio de Microsoft : https://techcommunity.microsoft.com/blog/copilot-studio-blog/where-do-i-govern-my-copilot-studio-agents/4572592
- Migration des agents Copilot Studio vers Entra Agent ID (preversion) : https://learn.microsoft.com/en-us/microsoft-copilot-studio/govern-migrate-api-entra-agent-identity
- Politiques de retention pour Copilot : https://learn.microsoft.com/fr-fr/purview/retention-policies-copilot


## Démonstration en vidéo

https://www.youtube.com/watch?v=P7IF1az68uw
