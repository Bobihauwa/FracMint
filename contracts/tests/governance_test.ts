import { Clarinet, Tx, Chain, Account, types } from "clarinet";

Clarinet.test({
  name: "Create proposal and vote flow",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const deployer = accounts.get("deployer")!;
    const w1 = accounts.get("wallet_1")!;

    // create asset
    let block = chain.mineBlock([
      Tx.contractCall("fractional-ownership", "create-asset", [
        types.uint(1000), // total value
        types.uint(100), // total tokens
        types.ascii("real_estate"),
        types.ascii("ipfs://meta"),
        types.ascii("Villa"),
        types.ascii("Luxury villa"),
        types.ascii("Location"),
        types.ascii("Docs")
      ], deployer.address)
    ]);
    const assetId = block.receipts[0].result.expectOk().expectUint(1);

    // issue tokens to wallet_1
    block = chain.mineBlock([
      Tx.contractCall("fractional-ownership", "issue-tokens", [types.uint(assetId), types.principal(w1.address), types.uint(40)], deployer.address)
    ]);
    block.receipts[0].result.expectOk();

    const currentHeight = chain.blockHeight;

    // create proposal starting next block lasting 15 blocks quorum 20
    block = chain.mineBlock([
      Tx.contractCall("governance", "create-proposal", [
        types.uint(assetId),
        types.ascii("Test"),
        types.ascii("Desc"),
        types.uint(currentHeight + 1),
        types.uint(currentHeight + 16),
        types.uint(20)
      ], deployer.address)
    ]);
    const proposalId = block.receipts[0].result.expectOk().expectUint(1);

    // advance one block and vote for by wallet_1
    block = chain.mineBlock([
      Tx.contractCall("governance", "vote", [types.uint(proposalId), types.uint(1)], w1.address)
    ]);
    block.receipts[0].result.expectOk();

    // fast forward beyond end
    chain.mineEmptyBlockUntil(currentHeight + 17);

    block = chain.mineBlock([
      Tx.contractCall("governance", "finalize", [types.uint(proposalId)], deployer.address)
    ]);
    const result = block.receipts[0].result.expectOk().expectTuple();
    result.passed.expectBool(true);
  }
});
