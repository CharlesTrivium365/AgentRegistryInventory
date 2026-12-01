#Requires -Modules Microsoft.Graph.Authentication

function Get-AgentRegistryInventory {
<#
.SYNOPSIS
    Liste en lecture seule les agents presents dans le registre des agents du locataire.

.DESCRIPTION
    Get-AgentRegistryInventory se connecte a Microsoft Graph puis interroge le registre
    des agents du centre d'administration Microsoft 365 avec la methode GET. La fonction
    parcourt toutes les pages de resultats puis retourne un objet PowerShell par agent trouve.

    La fonction ne fait aucune ecriture. Elle appelle uniquement le point d'API
    https://graph.microsoft.com/v1.0/copilot/admin/catalog/packages avec la permission
    CopilotPackages.Read.All (role AI Administrator).

    Les noms de proprietes des objets retournes sont ceux que Microsoft Graph renvoie.
    Cette API est en preversion puis requiert une licence Microsoft Agent 365.

.PARAMETER SkipConnect
    Reutilise une session Microsoft Graph deja ouverte au lieu d'appeler Connect-MgGraph.
    Utile quand vous etes deja connecte avec la permission CopilotPackages.Read.All.

.EXAMPLE
    Get-AgentRegistryInventory

    Ouvre une session Microsoft Graph puis retourne un objet par agent du registre.

.EXAMPLE
    Get-AgentRegistryInventory -Verbose | Format-Table

    Affiche la progression de lecture des pages puis presente les agents sous forme de table.

.EXAMPLE
    $agents = Get-AgentRegistryInventory -SkipConnect
    $agents.Count

    Reutilise la session courante puis compte les agents retournes.

.OUTPUTS
    System.Management.Automation.PSCustomObject

.NOTES
    Lecture seule. Aucune donnee n'est modifiee dans le locataire.
#>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter()]
        [switch]$SkipConnect
    )

    $graphScope = 'CopilotPackages.Read.All'
    $registryUri = 'https://graph.microsoft.com/v1.0/copilot/admin/catalog/packages'

    if ($SkipConnect.IsPresent) {
        Write-Verbose 'Reutilisation de la session Microsoft Graph existante.'
    }
    else {
        Write-Verbose "Connexion a Microsoft Graph avec la permission $graphScope."
        Connect-MgGraph -Scopes $graphScope
    }

    $nextUri = $registryUri
    $pageNumber = 0

    while (-not [string]::IsNullOrEmpty($nextUri)) {
        $pageNumber++
        Write-Verbose "Lecture de la page $pageNumber du registre des agents."

        $response = Invoke-MgGraphRequest -Method GET -Uri $nextUri

        $pageItems = @()
        $nextUri = $null

        if ($response -is [System.Collections.IDictionary]) {
            if ($response.Contains('value')) {
                $pageItems = $response['value']
            }
            if ($response.Contains('@odata.nextLink')) {
                $nextUri = [string]$response['@odata.nextLink']
            }
        }

        foreach ($item in $pageItems) {
            [pscustomobject]$item
        }
    }
}

function Export-AgentRegistryInventoryReport {
<#
.SYNOPSIS
    Produit un rapport HTML simple a partir d'un inventaire d'agents.

.DESCRIPTION
    Export-AgentRegistryInventoryReport accepte les objets d'inventaire par le pipeline
    puis ecrit un fichier HTML a l'emplacement indique. Le rapport reprend les proprietes
    renvoyees par Microsoft Graph pour chaque agent. Cette fonction ne touche pas au locataire.

.PARAMETER InputObject
    Un ou plusieurs objets d'agent, generalement produits par Get-AgentRegistryInventory.

.PARAMETER Path
    Chemin du fichier HTML a ecrire.

.EXAMPLE
    Get-AgentRegistryInventory | Export-AgentRegistryInventoryReport -Path ./inventaire-agents.html

    Genere l'inventaire puis ecrit un rapport HTML dans le dossier courant.

.OUTPUTS
    System.IO.FileInfo

.NOTES
    Lecture seule cote locataire. Seul un fichier local est ecrit.
#>
    [CmdletBinding()]
    [OutputType([System.IO.FileInfo])]
    param(
        [Parameter(ValueFromPipeline)]
        [psobject]$InputObject,

        [Parameter(Mandatory)]
        [string]$Path
    )

    begin {
        $agents = [System.Collections.Generic.List[psobject]]::new()
    }

    process {
        if ($null -ne $InputObject) {
            $agents.Add($InputObject)
        }
    }

    end {
        $generatedOn = (Get-Date).ToString('yyyy-MM-dd HH:mm')
        $style = @'
<style>
body { font-family: Segoe UI, Arial, sans-serif; margin: 2rem; color: #1a1a1a; }
h1 { font-size: 1.4rem; }
table { border-collapse: collapse; width: 100%; }
th, td { border: 1px solid #c8c8c8; padding: 6px 10px; text-align: left; vertical-align: top; }
th { background: #f0f0f0; }
p { color: #444; }
</style>
'@
        $intro = "<h1>Inventaire du registre des agents</h1><p>Rapport en lecture seule genere le $generatedOn. Nombre d'agents listes : $($agents.Count).</p>"
        $footer = '<p>Donnees fournies par Microsoft Graph. Cette API est en preversion.</p>'

        $html = $agents | ConvertTo-Html -Head $style -PreContent $intro -PostContent $footer
        $html | Out-File -FilePath $Path -Encoding utf8

        Get-Item -LiteralPath $Path
    }
}

Export-ModuleMember -Function 'Get-AgentRegistryInventory', 'Export-AgentRegistryInventoryReport'
