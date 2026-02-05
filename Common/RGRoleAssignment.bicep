param roleAssignments roleAssignmentType[]

type roleAssignmentType = {
  principalId: string
  roleDefinitionId: string
  principalType: string?
}

resource roleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = [
  for assignment in roleAssignments: {
    name: guid(resourceGroup().id, assignment.principalId, assignment.roleDefinitionId)
    scope: resourceGroup()
    properties: {
      principalId: assignment.principalId
      roleDefinitionId: assignment.roleDefinitionId
      principalType: assignment.?principalType
    }
  }
]
