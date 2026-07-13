// INSECURE Bicep - IaC security lab. DO NOT DEPLOY to a real subscription.
// Scan with:  checkov -f iac/bicep/insecure/main.bicep
//             trivy config iac/bicep/insecure

param location string = resourceGroup().location

resource storage 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: 'insecurebiceplab01'
  location: location
  sku: { name: 'Standard_LRS' }
  kind: 'StorageV2'
  properties: {
    allowBlobPublicAccess: true        // VULN: public blob access
    minimumTlsVersion: 'TLS1_0'        // VULN: weak TLS
    supportsHttpsTrafficOnly: false    // VULN: HTTP allowed
    networkAcls: { defaultAction: 'Allow' }  // VULN: open network
  }
}

resource nsg 'Microsoft.Network/networkSecurityGroups@2023-05-01' = {
  name: 'insecure-bicep-nsg'
  location: location
  properties: {
    securityRules: [
      {
        name: 'AllowRdpFromInternet'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourceAddressPrefix: '*'       // VULN: RDP open to internet
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '3389'
        }
      }
    ]
  }
}

// VULN: diagnostic settings never configured -> no audit logging
