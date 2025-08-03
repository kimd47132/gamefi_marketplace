
import { describe, expect, it } from "vitest";

const accounts = simnet.getAccounts();
const address1 = accounts.get("wallet_1")!;
const address2 = accounts.get("wallet_2")!;

describe("Basic NFT Tests", () => {
  it("ensures simnet is well initialised", () => {
    expect(simnet.blockHeight).toBeDefined();
  });

  it("can mint NFT", () => {
    const { result } = simnet.callPublicFn(
      "basic-nft",
      "mint",
      [
        Cl.principal(address1),
        Cl.stringAscii("Test NFT"),
        Cl.stringAscii("A test NFT for marketplace"),
        Cl.stringAscii("https://example.com/image.png"),
        Cl.stringAscii('{"attributes": []}')
      ],
      address1
    );
    expect(result).toBeOk(Cl.uint(1));
  });

  it("can get last token ID", () => {
    // First mint an NFT
    simnet.callPublicFn(
      "basic-nft",
      "mint",
      [
        Cl.principal(address1),
        Cl.stringAscii("Test NFT"),
        Cl.stringAscii("A test NFT for marketplace"),
        Cl.stringAscii("https://example.com/image.png"),
        Cl.stringAscii('{"attributes": []}')
      ],
      address1
    );

    const { result } = simnet.callReadOnlyFn("basic-nft", "get-last-token-id", [], address1);
    expect(result).toBeOk(Cl.uint(1));
  });

  it("can get token metadata", () => {
    // First mint an NFT
    simnet.callPublicFn(
      "basic-nft",
      "mint",
      [
        simnet.types.principal(address1),
        simnet.types.ascii("Test NFT"),
        simnet.types.ascii("A test NFT for marketplace"),
        simnet.types.ascii("https://example.com/image.png"),
        simnet.types.ascii('{"attributes": []}')
      ],
      address1
    );

    const { result } = simnet.callReadOnlyFn("basic-nft", "get-token-metadata", [simnet.types.uint(1)], address1);
    expect(result).toBeOk(simnet.types.some(simnet.types.tuple({
      name: simnet.types.ascii("Test NFT"),
      description: simnet.types.ascii("A test NFT for marketplace"),
      "image-uri": simnet.types.ascii("https://example.com/image.png"),
      metadata: simnet.types.ascii('{"attributes": []}'),
      "created-at": simnet.types.uint(2),
      creator: simnet.types.principal(address1)
    })));
  });

  it("can transfer NFT", () => {
    // First mint an NFT
    simnet.callPublicFn(
      "basic-nft",
      "mint",
      [
        simnet.types.principal(address1),
        simnet.types.ascii("Test NFT"),
        simnet.types.ascii("A test NFT for marketplace"),
        simnet.types.ascii("https://example.com/image.png"),
        simnet.types.ascii('{"attributes": []}')
      ],
      address1
    );

    // Transfer NFT
    const { result } = simnet.callPublicFn(
      "basic-nft",
      "transfer",
      [
        simnet.types.uint(1),
        simnet.types.principal(address1),
        simnet.types.principal(address2)
      ],
      address1
    );
    expect(result).toBeOk(simnet.types.bool(true));

    // Check new owner
    const { result: ownerResult } = simnet.callReadOnlyFn("basic-nft", "get-owner", [simnet.types.uint(1)], address1);
    expect(ownerResult).toBeOk(simnet.types.some(simnet.types.principal(address2)));
  });
});
