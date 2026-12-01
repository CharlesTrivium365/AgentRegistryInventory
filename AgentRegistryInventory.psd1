@{
    RootModule        = 'AgentRegistryInventory.psm1'
    ModuleVersion     = '1.0.0'
    GUID              = 'b3d9f2a1-7c4e-4f8a-9d2b-1e6c5a4f0d93'
    Author            = 'Charles Jenkins'
    CompanyName       = 'Charles Jenkins'
    Copyright         = '(c) 2026 Charles Jenkins'
    Description       = 'Outil PowerShell en lecture seule qui interroge le registre des agents Microsoft via Microsoft Graph puis liste les agents que votre locataire expose.'
    PowerShellVersion = '5.1'
    RequiredModules   = @('Microsoft.Graph.Authentication')
    FunctionsToExport = @('Get-AgentRegistryInventory', 'Export-AgentRegistryInventoryReport')
    CmdletsToExport   = @()
    VariablesToExport = @()
    AliasesToExport   = @()
    PrivateData = @{
        PSData = @{
            Tags = @('Copilot', 'CopilotStudio', 'Agents', 'Governance', 'MicrosoftGraph', 'Inventory')
        }
    }
}
