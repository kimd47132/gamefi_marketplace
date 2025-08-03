#!/usr/bin/env ts-node

/**
 * GameFi NFT Marketplace Interaction Script
 * 
 * This script demonstrates how to interact with the deployed NFT marketplace contracts
 * on Stacks Testnet.
 */

import {
  makeContractCall,
  makeContractDeploy,
  broadcastTransaction,
  AnchorMode,
  PostConditionMode,
  createStacksPrivateKey,
  getAddressFromPrivateKey,
  TransactionVersion,
  makeSTXTokenTransfer,
  estimateContractFunctionCall,
} from '@stacks/transactions';
import { StacksTestnet } from '@stacks/network';
import fetch from 'cross-fetch';

// Configuration
const NETWORK = new StacksTestnet();
const CONTRACT_ADDRESS = 'STR0426R5W2NAV7D7AVXZXFSDZPANYV1PW8A3KXD';
const PRIVATE_KEY = 'energy slot inch educate tell amused rule thought cabin angle high affair memory minimum glance manage brain narrow aim punch rain immune goose slab';

// Convert mnemonic to private key (you'll need to implement this or use a library)
// For now, using a placeholder - in real usage, derive from mnemonic
const privateKey = createStacksPrivateKey('your-private-key-here'); // Replace with actual key
const senderAddress = getAddressFromPrivateKey(privateKey.data, TransactionVersion.Testnet);

console.log('🚀 GameFi NFT Marketplace Interaction Script');
console.log('📍 Contract Address:', CONTRACT_ADDRESS);
console.log('👤 Sender Address:', senderAddress);
console.log('🌐 Network: Stacks Testnet');
console.log('');

/**
 * Mint a new NFT
 */
async function mintNFT(
  recipient: string,
  name: string,
  description: string,
  imageUri: string,
  metadata: string
) {
  console.log('🎨 Minting NFT...');
  
  const txOptions = {
    contractAddress: CONTRACT_ADDRESS,
    contractName: 'basic-nft',
    functionName: 'mint',
    functionArgs: [
      { type: 'principal', value: recipient },
      { type: 'string-ascii', value: name },
      { type: 'string-ascii', value: description },
      { type: 'string-ascii', value: imageUri },
      { type: 'string-ascii', value: metadata }
    ],
    senderKey: privateKey.data,
    network: NETWORK,
    anchorMode: AnchorMode.Any,
    postConditionMode: PostConditionMode.Allow,
  };

  try {
    const transaction = await makeContractCall(txOptions);
    const broadcastResponse = await broadcastTransaction(transaction, NETWORK);
    console.log('✅ NFT Mint Transaction:', broadcastResponse.txid);
    return broadcastResponse.txid;
  } catch (error) {
    console.error('❌ Error minting NFT:', error);
    throw error;
  }
}

/**
 * List NFT for sale
 */
async function listNFT(tokenId: number, price: number) {
  console.log(`🏪 Listing NFT #${tokenId} for ${price} microSTX...`);
  
  const txOptions = {
    contractAddress: CONTRACT_ADDRESS,
    contractName: 'simple-marketplace',
    functionName: 'list-nft',
    functionArgs: [
      { type: 'trait_reference', value: `${CONTRACT_ADDRESS}.basic-nft` },
      { type: 'uint', value: tokenId },
      { type: 'uint', value: price }
    ],
    senderKey: privateKey.data,
    network: NETWORK,
    anchorMode: AnchorMode.Any,
    postConditionMode: PostConditionMode.Allow,
  };

  try {
    const transaction = await makeContractCall(txOptions);
    const broadcastResponse = await broadcastTransaction(transaction, NETWORK);
    console.log('✅ NFT List Transaction:', broadcastResponse.txid);
    return broadcastResponse.txid;
  } catch (error) {
    console.error('❌ Error listing NFT:', error);
    throw error;
  }
}

/**
 * Buy NFT from marketplace
 */
async function buyNFT(tokenId: number) {
  console.log(`💰 Buying NFT #${tokenId}...`);
  
  const txOptions = {
    contractAddress: CONTRACT_ADDRESS,
    contractName: 'simple-marketplace',
    functionName: 'buy-nft',
    functionArgs: [
      { type: 'trait_reference', value: `${CONTRACT_ADDRESS}.basic-nft` },
      { type: 'uint', value: tokenId }
    ],
    senderKey: privateKey.data,
    network: NETWORK,
    anchorMode: AnchorMode.Any,
    postConditionMode: PostConditionMode.Allow,
  };

  try {
    const transaction = await makeContractCall(txOptions);
    const broadcastResponse = await broadcastTransaction(transaction, NETWORK);
    console.log('✅ NFT Purchase Transaction:', broadcastResponse.txid);
    return broadcastResponse.txid;
  } catch (error) {
    console.error('❌ Error buying NFT:', error);
    throw error;
  }
}

/**
 * Get marketplace statistics
 */
async function getMarketplaceStats() {
  console.log('📊 Fetching marketplace statistics...');
  
  const url = `${NETWORK.coreApiUrl}/v2/contracts/call-read/${CONTRACT_ADDRESS}/simple-marketplace/get-marketplace-stats`;
  
  try {
    const response = await fetch(url, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        sender: senderAddress,
        arguments: []
      })
    });
    
    const result = await response.json();
    console.log('📈 Marketplace Stats:', result);
    return result;
  } catch (error) {
    console.error('❌ Error fetching stats:', error);
    throw error;
  }
}

/**
 * Get NFT metadata
 */
async function getNFTMetadata(tokenId: number) {
  console.log(`🔍 Fetching NFT #${tokenId} metadata...`);
  
  const url = `${NETWORK.coreApiUrl}/v2/contracts/call-read/${CONTRACT_ADDRESS}/basic-nft/get-token-metadata`;
  
  try {
    const response = await fetch(url, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        sender: senderAddress,
        arguments: [`0x${tokenId.toString(16).padStart(32, '0')}`] // Convert to hex
      })
    });
    
    const result = await response.json();
    console.log(`🎨 NFT #${tokenId} Metadata:`, result);
    return result;
  } catch (error) {
    console.error('❌ Error fetching NFT metadata:', error);
    throw error;
  }
}

/**
 * Main demo function
 */
async function runDemo() {
  try {
    console.log('🎮 Starting GameFi NFT Marketplace Demo...\n');
    
    // 1. Get initial marketplace stats
    await getMarketplaceStats();
    console.log('');
    
    // 2. Mint a sample NFT
    const mintTxId = await mintNFT(
      senderAddress,
      'Legendary Sword',
      'A powerful sword forged in the depths of the volcano',
      'https://example.com/legendary-sword.png',
      '{"rarity": "legendary", "attack": 150, "durability": 100}'
    );
    console.log('');
    
    // Wait for transaction to be mined (in real app, you'd poll for confirmation)
    console.log('⏳ Waiting for mint transaction to confirm...');
    console.log('');
    
    // 3. Get NFT metadata (assuming token ID 1)
    setTimeout(async () => {
      await getNFTMetadata(1);
      console.log('');
      
      // 4. List NFT for sale (1 STX = 1,000,000 microSTX)
      const listTxId = await listNFT(1, 1000000);
      console.log('');
      
      // 5. Get updated marketplace stats
      setTimeout(async () => {
        await getMarketplaceStats();
        console.log('');
        console.log('🎉 Demo completed! Check the transactions on Stacks Explorer:');
        console.log(`   Mint: https://explorer.hiro.so/txid/${mintTxId}?chain=testnet`);
        console.log(`   List: https://explorer.hiro.so/txid/${listTxId}?chain=testnet`);
      }, 30000); // Wait 30 seconds
      
    }, 60000); // Wait 60 seconds for mint to confirm
    
  } catch (error) {
    console.error('❌ Demo failed:', error);
  }
}

// Export functions for use in other scripts
export {
  mintNFT,
  listNFT,
  buyNFT,
  getMarketplaceStats,
  getNFTMetadata
};

// Run demo if this script is executed directly
if (require.main === module) {
  runDemo();
}
