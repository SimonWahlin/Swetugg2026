Select-AzSubscription -Subscription 'EsLZ-LandingZone-001'

$params = @{
    Name                         = 'Prereqs'
    Location                     = 'SwedenCentral'
    ActionOnUnmanage             = 'DeleteAll'
    DenySettingsMode             = 'None'
    TemplateFile                 = 'Common/prereqs.bicep'
    TemplateParameterObject      = @{
        RGName                       = 'Swetugg'
    }
    Force                        = $true
}
New-AzSubscriptionDeploymentStack @params


$params = @{
    Name                           = 'namespace-for-eventhub'
    Location                       = 'SwedenCentral'
    DeploymentResourceGroupName    = 'Swetugg'
    ActionOnUnmanage               = 'DeleteAll'
    DenySettingsMode               = 'DenyWriteAndDelete'
    DenySettingsApplyToChildScopes = $false
    TemplateFile                   = 'Demo-EventHub/Namespace.bicep'
    TemplateParameterObject        = @{
        name                           = 'swetuggdemo2026-evh'
    }
    Force                        = $true
}
New-AzSubscriptionDeploymentStack @params