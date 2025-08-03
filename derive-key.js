import { TransactionVersion } from '@stacks/transactions';
import { generateWallet, getStxAddress } from '@stacks/wallet-sdk';

const mnemonic = "energy slot inch educate tell amused rule thought cabin angle high affair memory minimum glance manage brain narrow aim punch rain immune goose slab";

async function deriveAddresses() {
  console.log('🔑 Deriving addresses from mnemonic...\n');
  
  try {
    // Try different account indices
    for (let accountIndex = 0; accountIndex < 5; accountIndex++) {
      const wallet = await generateWallet({
        secretKey: mnemonic,
        password: '',
      });
      
      const account = wallet.accounts[accountIndex];
      if (account) {
        const testnetAddress = getStxAddress({
          account,
          transactionVersion: TransactionVersion.Testnet,
        });
        
        const mainnetAddress = getStxAddress({
          account,
          transactionVersion: TransactionVersion.Mainnet,
        });
        
        console.log(`Account ${accountIndex}:`);
        console.log(`  Testnet: ${testnetAddress}`);
        console.log(`  Mainnet: ${mainnetAddress}`);
        console.log(`  Private Key: ${account.stxPrivateKey}`);
        console.log('');
        
        // Check if this matches our target address
        if (testnetAddress === 'SPR0426R5W2NAV7D7AVXZXFSDZPANYV1PX0W2C9Q') {
          console.log('✅ Found matching address!');
          console.log(`Private Key: ${account.stxPrivateKey}`);
          return account.stxPrivateKey;
        }
      }
    }
    
    console.log('❌ Target address not found in first 5 accounts');
    
  } catch (error) {
    console.error('Error deriving addresses:', error);
  }
}

deriveAddresses();
