# ERC20DrainTrap

A smart contract security trap designed to detect and alert on potentially malicious ERC20 token approval patterns that could lead to wallet drainage attacks.

## Overview

ERC20DrainTrap is a monitoring contract that implements the ITrap interface from the Drosera security framework. It continuously monitors ERC20 token approvals to detect suspicious patterns that are commonly used in wallet drainage attacks and other malicious activities.

## Features

- **Real-time Monitoring**: Continuously monitors ERC20 token approvals
- **Malicious Pattern Detection**: Identifies potentially dangerous approval patterns
- **Customizable Protection**: Can be configured to protect specific wallet addresses
- **Detailed Alerting**: Provides comprehensive alert data when threats are detected

## Use Cases

### 1. Personal Wallet Protection

**Scenario**: Protecting your personal cryptocurrency wallet from approval-based attacks

**Implementation**:
```solidity
// Deploy with your wallet address
constructor() {
    myWallet = 0xYourWalletAddress;
}
```

**Benefits**:
- Monitors all ERC20 token approvals on your wallet
- Alerts when unlimited or excessive approvals are detected
- Helps prevent token drainage through malicious smart contracts

### 2. DeFi Protocol Security

**Scenario**: DeFi protocols monitoring user approvals to detect potential security threats

**Use Case**:
- Monitor user interactions with your protocol
- Detect when users might be falling victim to phishing attacks
- Implement automated warnings or transaction blocking

**Example Alert Triggers**:
- User approves unlimited tokens to unknown contracts
- Approval amount equals or exceeds current token balance
- Suspicious spender addresses with known attack patterns

### 3. Institutional Wallet Monitoring

**Scenario**: Large institutions or DAOs protecting treasury wallets

**Implementation Benefits**:
- Monitor multiple wallet addresses by deploying multiple trap instances
- Set up automated responses to suspicious approvals
- Maintain audit trails of all approval activities

**Risk Mitigation**:
- Prevents insider threats through excessive approvals
- Detects compromised admin keys
- Provides early warning system for treasury drainage attempts

### 4. Exchange Hot Wallet Protection

**Scenario**: Cryptocurrency exchanges protecting their hot wallets

**Security Features**:
- Monitor withdrawal wallet approvals
- Detect unusual approval patterns that might indicate compromise
- Implement circuit breakers for suspicious activities

### 5. Smart Contract Wallet Security

**Scenario**: Multisig and smart contract wallets with additional security layers

**Integration Points**:
- Add trap monitoring to existing security frameworks
- Combine with other security modules for comprehensive protection
- Implement automated governance responses to threats

### 6. Portfolio Management Services

**Scenario**: Asset management platforms protecting client funds

**Client Protection**:
- Monitor all client wallet approvals
- Detect potential social engineering attacks
- Provide real-time security alerts to clients

### 7. Security Research and Analysis

**Scenario**: Security researchers studying attack patterns

**Research Applications**:
- Collect data on approval-based attack attempts
- Analyze trends in wallet drainage techniques
- Develop improved security measures

**Data Collection**:
- Track approval amounts and patterns
- Identify frequently used malicious contracts
- Build databases of known attack vectors

### 8. Insurance and Risk Assessment

**Scenario**: DeFi insurance protocols assessing risk

**Risk Metrics**:
- Monitor policyholder approval behaviors
- Adjust premiums based on security practices
- Detect potential fraud or negligence

### 9. Educational and Testing Environments

**Scenario**: Educational platforms teaching DeFi security

**Learning Applications**:
- Demonstrate common attack vectors
- Test security responses in safe environments
- Train users to recognize malicious approvals

### 10. Cross-Chain Security Monitoring

**Scenario**: Multi-chain portfolio protection

**Implementation Strategy**:
- Deploy trap contracts on multiple chains
- Monitor cross-chain approval patterns
- Detect coordinated multi-chain attacks

## Alert Types

### Danger Alerts
- **Trigger**: `approveAmount >= currentBalance && currentBalance > 0`
- **Meaning**: User is approving their entire token balance or more
- **Risk Level**: High - Potential immediate token drainage

### Warning Alerts  
- **Trigger**: `approveAmount >= type(uint256).max / 2`
- **Meaning**: Near-unlimited approval granted
- **Risk Level**: Medium to High - Creates long-term vulnerability

## Technical Implementation

### Data Collection
The `collect()` function returns:
- Protected wallet address
- Current timestamp
- Additional monitoring metadata

### Threat Detection
The `shouldRespond()` function analyzes:
- Token contract addresses
- Spender addresses (potential attackers)
- Approval amounts vs. current balances
- Historical approval patterns

### Response Triggers
- Excessive approval amounts
- Unlimited or near-unlimited approvals
- Approvals to suspicious contract addresses
- Rapid succession of large approvals

## Best Practices

1. **Regular Updates**: Keep the protected wallet address updated
2. **Integration**: Combine with other security measures
3. **Monitoring**: Set up automated alert handling
4. **Testing**: Regularly test the trap functionality
5. **Documentation**: Maintain records of all alerts and responses

## Security Considerations

- The trap contract itself should be thoroughly audited
- Protected wallet addresses should be verified
- Alert thresholds may need adjustment based on use case
- Consider gas costs for continuous monitoring

## License

MIT License - See LICENSE file for details