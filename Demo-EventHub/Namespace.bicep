@description('The resource name')
param name string

resource eventHub 'Microsoft.EventHub/namespaces@2025-05-01-preview' = {
  name: name
  location: resourceGroup().location
  sku: {
    name: 'Basic'
  }
}

