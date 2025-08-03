#!/usr/bin/env python3

"""
Script to find the correct derivation path for the target Stacks address
"""

import hashlib
import hmac
from mnemonic import Mnemonic
from bip32 import BIP32
import base58

def mnemonic_to_seed(mnemonic_phrase, passphrase=""):
    """Convert mnemonic to seed"""
    mnemo = Mnemonic("english")
    seed = mnemo.to_seed(mnemonic_phrase, passphrase)
    return seed

def derive_stacks_address(seed, derivation_path="m/44'/5757'/0'/0/0", version_byte=0x3f):
    """Derive Stacks address from seed and derivation path"""
    try:
        bip32 = BIP32.from_seed(seed)
        private_key = bip32.get_privkey_from_path(derivation_path)

        # Stacks uses secp256k1 public key
        public_key = bip32.get_pubkey_from_path(derivation_path)

        # Hash the public key
        sha256_hash = hashlib.sha256(public_key).digest()
        ripemd160_hash = hashlib.new('ripemd160', sha256_hash).digest()

        # Add version byte
        versioned_hash = bytes([version_byte]) + ripemd160_hash

        # Calculate checksum
        checksum = hashlib.sha256(hashlib.sha256(versioned_hash).digest()).digest()[:4]

        # Create final address
        address_bytes = versioned_hash + checksum
        address = base58.b58encode(address_bytes).decode('utf-8')

        return address, private_key.hex()

    except Exception as e:
        return None, None

def main():
    mnemonic = "energy slot inch educate tell amused rule thought cabin angle high affair memory minimum glance manage brain narrow aim punch rain immune goose slab"
    target_address = "SPR0426R5W2NAV7D7AVXZXFSDZPANYV1PX0W2C9Q"
    deployed_address = "STR0426R5W2NAV7D7AVXZXFSDZPANYV1PW8A3KXD"
    
    print(f"🔍 Searching for derivation path that generates: {target_address}")
    print()
    
    seed = mnemonic_to_seed(mnemonic)
    
    # Try different derivation paths and version bytes
    paths_to_try = []

    # Generate more paths
    for account in range(10):
        for change in range(2):
            for address_index in range(10):
                paths_to_try.append(f"m/44'/5757'/{account}'/{change}/{address_index}")

    # Also try different coin types
    for coin_type in [0, 1, 5757]:
        for account in range(5):
            paths_to_try.append(f"m/44'/{coin_type}'/{account}'/0/0")
    
    # Try different version bytes
    version_bytes_to_try = [0x1a, 0x16, 0x3f, 0x40, 0x41, 0x42, 0x43, 0x44, 0x45]

    for version_byte in version_bytes_to_try:
        print(f"Trying version byte: 0x{version_byte:02x}")
        for i, path in enumerate(paths_to_try[:20]):  # Limit to first 20 paths for each version
            address, private_key = derive_stacks_address(seed, path, version_byte)
            if address:
                if address == target_address:
                    print(f"✅ FOUND MATCH!")
                    print(f"  Version Byte: 0x{version_byte:02x}")
                    print(f"  Derivation Path: {path}")
                    print(f"  Address: {address}")
                    print(f"  Private Key: {private_key}")
                    return private_key
                elif address == deployed_address:
                    print(f"🔍 FOUND DEPLOYED ADDRESS!")
                    print(f"  Version Byte: 0x{version_byte:02x}")
                    print(f"  Derivation Path: {path}")
                    print(f"  Address: {address}")
                    print(f"  Private Key: {private_key}")
                    print()
                elif i < 3:  # Only print first 3 addresses for each version byte
                    print(f"  {path}: {address}")
        print()
    
    print("❌ Target address not found with standard derivation paths")
    return None

if __name__ == "__main__":
    main()
