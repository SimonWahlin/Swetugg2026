Select-AzSubscription -Subscription 'EsLZ-LandingZone-001'

$params = @{
    Name                           = 'sue-stack'
    Location                       = 'SwedenCentral'
    DeploymentResourceGroupName    = 'Swetugg'
    ActionOnUnmanage               = 'DeleteAll'
    DenySettingsMode               = 'DenyWriteAndDelete'
    DenySettingsApplyToChildScopes = $false
    TemplateFile                   = 'EventHub.bicep'
    TemplateParameterObject        = @{
        eventhubNamespaceName          = 'swetuggdemo2026-evh'
        eventHubName                   = 'sue-event'
    }
    Force                          = $true
}
New-AzSubscriptionDeploymentStack @params 