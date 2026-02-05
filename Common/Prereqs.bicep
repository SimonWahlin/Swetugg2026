targetScope = 'subscription'

param RGName string
param armTemplate object = loadJsonContent('empty.json')
param location string = 'swedencentral'

resource RG 'Microsoft.Resources/resourceGroups@2025-04-01' = {
  name: RGName
  location: location
}

// Principal IDs
var SuePrincipalId = 'fe872136-10f2-49fe-8e1b-a9ca2144ed1c'

// Role Definition IDs
var ownerRoleDefinitionId = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '8e3af657-a8ff-443c-a75c-2fe8c4bcb635')
var stackLeastPrivRoleDefinitionId = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', guid('stack-least-priv-role', subscription().id))
// var appConfigDataOwnerRoleDefinitionId = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '5ae67dd6-50cb-40e7-96ff-dc2bfa4b606b')

// Assign Roles at Resource Group Scope
// Sue gets Owner on Resource Group
module rgRoleAssignment 'RGRoleAssignment.bicep' = {
  name: 'rgRoleAssignment'
  scope: RG
  params: {
    roleAssignments: [
      {
        principalId: SuePrincipalId
        roleDefinitionId: ownerRoleDefinitionId
      }
    ]
  }
}

// Deploy Stack Least Privilege Role Definition and assign to Sue
// This gives the validate/action permission on the subscription scope
resource stackLeastPrivRoleDef 'Microsoft.Authorization/roleDefinitions@2022-05-01-preview' = {
  name: guid('stack-least-priv-role', subscription().id)
  properties: {
    roleName: 'Stack Least Privilege Role'
    description: 'Custom role with least privilege permissions for deployment stacks.'
    type: 'CustomRole'
    permissions: [
      {
        actions: [
          'Microsoft.Resources/deploymentStacks/validate/action'
        ]
      }
    ]
    assignableScopes: [
      subscription().id
    ]
  }
}
resource stackLeastPrivRoleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(subscription().id, SuePrincipalId, stackLeastPrivRoleDefinitionId)
  properties: {
    principalId: SuePrincipalId
    roleDefinitionId: stackLeastPrivRoleDef.id
  }
}

// Deploy placeholder Deployment Stack for Sue
// and assign permissions to the stack
resource sueStack 'Microsoft.Resources/deploymentStacks@2024-03-01' = {
  name: 'sue-stack'
  location: location
  properties: {
    actionOnUnmanage: {
      resources: 'delete'
      managementGroups: 'delete'
      resourceGroups: 'delete'
    }
    denySettings: {
      mode: 'denyWriteAndDelete'
      applyToChildScopes: false
    }
    bypassStackOutOfSyncError: true
    deploymentScope: '${subscription().id}/resourceGroups/${RG.name}'
    template: armTemplate
  }
}
var deploymentStackOwnerRoleDefinitionId = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', 'adb29209-aa1d-457b-a786-c913953d2891')
resource sueStackRoleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(sueStack.id, SuePrincipalId, deploymentStackOwnerRoleDefinitionId)
  scope: sueStack
  properties: {
    principalId: SuePrincipalId
    roleDefinitionId: deploymentStackOwnerRoleDefinitionId
  }
}
