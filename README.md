# 🎮 Project 8: GameFi NFT Marketplace

A complete NFT marketplace smart contract system built on Stacks blockchain for GameFi applications.

## 🚀 Quick Start

### Deployed Contracts (Testnet)
- **Basic NFT**: `STR0426R5W2NAV7D7AVXZXFSDZPANYV1PW8A3KXD.basic-nft`
- **Marketplace**: `STR0426R5W2NAV7D7AVXZXFSDZPANYV1PW8A3KXD.simple-marketplace`

### Installation
```bash
git clone <repository>
cd project8_gamefi_marketplace
npm install
```

### Testing
```bash
npm test
```

### Deployment
```bash
clarinet deployments generate --testnet --medium-cost
clarinet deployments apply --testnet
```

## 📋 Features

### 🎨 NFT Contract (`basic-nft.clar`)
- **Mint NFTs** with rich metadata (name, description, image, custom attributes)
- **Transfer ownership** securely between users
- **Burn NFTs** to remove from circulation
- **Update metadata** (if not frozen)
- **Freeze metadata** permanently
- **Configurable base URI** for token metadata

### 🏪 Marketplace Contract (`simple-marketplace.clar`)
- **List NFTs** for sale with custom pricing
- **Buy NFTs** with STX payments
- **Cancel listings** anytime
- **Update prices** for active listings
- **Automatic fee collection** (2.5% marketplace fee)
- **User listing management**
- **Marketplace statistics** tracking

## 💰 Economics

- **Marketplace Fee**: 2.5% of sale price
- **Payment Method**: STX tokens
- **Fee Distribution**: Automatic to fee recipient
- **Listing**: Free (only gas costs)

## 🔧 Usage Examples

### Mint an NFT
```clarity
(contract-call? .basic-nft mint 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM 
  "Dragon Sword" 
  "A legendary weapon from ancient times" 
  "https://example.com/dragon-sword.png" 
  "{\"rarity\": \"legendary\", \"attack\": 200}")
```

### List NFT for Sale
```clarity
(contract-call? .simple-marketplace list-nft 
  .basic-nft 
  u1 
  u5000000) ;; 5 STX
```

### Buy NFT
```clarity
(contract-call? .simple-marketplace buy-nft 
  .basic-nft 
  u1)
```

### Check Marketplace Stats
```clarity
(contract-call? .simple-marketplace get-marketplace-stats)
```

## 🏗️ Architecture

```
┌─────────────────┐    ┌──────────────────────┐
│   Basic NFT     │    │  Simple Marketplace  │
│   Contract      │◄───┤     Contract         │
├─────────────────┤    ├──────────────────────┤
│ • mint()        │    │ • list-nft()         │
│ • transfer()    │    │ • buy-nft()          │
│ • burn()        │    │ • cancel-listing()   │
│ • update-meta() │    │ • update-price()     │
│ • freeze-meta() │    │ • get-stats()        │
└─────────────────┘    └──────────────────────┘
```

## 📊 Data Structures

### NFT Metadata
```clarity
{
  name: (string-ascii 64),
  description: (string-ascii 256),
  image-uri: (string-ascii 256),
  metadata: (string-ascii 512),
  created-at: uint,
  creator: principal
}
```

### Marketplace Listing
```clarity
{
  seller: principal,
  price: uint,
  listed-at: uint
}
```

## 🧪 Testing

### Test Coverage
- ✅ NFT minting and metadata
- ✅ NFT transfers and ownership
- ✅ Marketplace listing/delisting
- ✅ NFT purchasing workflow
- ✅ Fee calculations
- ✅ Error handling
- ✅ Access control

### Run Tests
```bash
npm test                    # Run all tests
npm run test:watch         # Watch mode
npm run test:coverage      # Coverage report
```

## 🔒 Security Features

- **Ownership Verification**: Only NFT owners can list/transfer
- **Access Control**: Admin functions restricted to contract owner
- **Fee Protection**: Automatic and transparent fee calculation
- **Transfer Validation**: Secure NFT ownership transfers
- **Marketplace Controls**: Enable/disable functionality

## 🌐 Integration

### Frontend Integration (React/Next.js)
```javascript
import { StacksTestnet } from '@stacks/network';
import { makeContractCall } from '@stacks/transactions';

const network = new StacksTestnet();
const contractAddress = 'STR0426R5W2NAV7D7AVXZXFSDZPANYV1PW8A3KXD';

// Mint NFT
const mintNFT = async (metadata) => {
  const txOptions = {
    network,
    contractAddress,
    contractName: 'basic-nft',
    functionName: 'mint',
    functionArgs: [/* ... */],
    senderKey: privateKey
  };
  
  return await makeContractCall(txOptions);
};
```

### API Integration
```javascript
// Get marketplace stats
const stats = await fetch(
  `https://api.testnet.hiro.so/v2/contracts/call-read/${contractAddress}/simple-marketplace/get-marketplace-stats`
);
```

## 📈 Marketplace Statistics

Track key metrics:
- **Total Volume**: All-time trading volume in STX
- **Total Sales**: Number of completed transactions
- **Active Listings**: Current NFTs for sale
- **Fee Collection**: Marketplace revenue

## 🎯 GameFi Use Cases

### Gaming Applications
- **In-Game Items**: Weapons, armor, consumables
- **Character NFTs**: Unique game characters
- **Land/Property**: Virtual real estate
- **Achievements**: Rare accomplishment tokens

### Marketplace Features
- **Rarity Filtering**: Sort by rarity levels
- **Price Discovery**: Market-driven pricing
- **Creator Royalties**: Future enhancement
- **Batch Operations**: Multiple NFT handling

## 🔮 Future Enhancements

### Phase 2 Features
- [ ] **Auction System**: Bidding mechanism
- [ ] **Royalty System**: Creator earnings on resales
- [ ] **Batch Operations**: Multiple NFT transactions
- [ ] **Advanced Metadata**: Rich attribute system
- [ ] **IPFS Integration**: Decentralized metadata storage

### Phase 3 Features
- [ ] **Cross-Chain Support**: Multi-blockchain NFTs
- [ ] **Governance Token**: Marketplace governance
- [ ] **Staking Rewards**: NFT holder benefits
- [ ] **Mobile App**: Native mobile experience


**🎮 Ready to build the future of GameFi!** 

Deploy your own NFT marketplace and start trading digital game assets on Stacks blockchain.
