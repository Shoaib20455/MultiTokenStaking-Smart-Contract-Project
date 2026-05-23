import { expect } from "chai";
import { network } from "hardhat";

describe("MultiTokenStaking", function () {
  let stakingContract: any, token: any, owner, user1: any;

  beforeEach(async function () {
    const { ethers } = await network.connect();
    [owner, user1] = await ethers.getSigners();
    
    // Deploy mock token
    const Token = await ethers.getContractFactory("ERC20Mock");
    token = await Token.deploy("Test Token", "TT", owner.address, ethers.parseEther("1000"));

    // Deploy staking contract - NO PARAMETER needed
    const MultiTokenStaking = await ethers.getContractFactory("MultiTokenStaking");
    stakingContract = await MultiTokenStaking.deploy();
    
    // Add token for staking
    await stakingContract.addToken(await token.getAddress(), 1000);
    
    // Transfer tokens to user1 and approve
    await token.transfer(user1.address, 100);
    await token.connect(user1).approve(await stakingContract.getAddress(), 100);
  });

  // Tests for simplified MultiTokenStaking contract:
  // 1. Adding a token for staking
  // 2. Staking tokens
  // 3. Claiming rewards
  // 4. Getting pending rewards

  it("should add a token for staking", async function () {
    const tokenInfo = await stakingContract.tokens(await token.getAddress());
    expect(tokenInfo.enabled).to.equal(true);
    expect(tokenInfo.rewardRate).to.equal(1000);
  });

  it("should stake tokens", async function () {
    await stakingContract.connect(user1).stake(await token.getAddress(), 50);
    
    const userInfo = await stakingContract.users(user1.address, await token.getAddress());
    expect(userInfo.amount).to.equal(50);
  });

  it("should calculate pending rewards correctly", async function () {
    await stakingContract.connect(user1).stake(await token.getAddress(), 50);
    
    // Increase time to accumulate rewards
    const { ethers } = await network.connect();
    await ethers.provider.send("evm_increaseTime", [3600]); // 1 hour
    await ethers.provider.send("evm_mine", []);
    
    const pendingRewards = await stakingContract.getPendingRewards(user1.address, await token.getAddress());
    expect(pendingRewards).to.be.gt(0);
  });

  it("should claim rewards", async function () {
    await stakingContract.connect(user1).stake(await token.getAddress(), 50);
    
    // Increase time to accumulate rewards
    const { ethers } = await network.connect();
    await ethers.provider.send("evm_increaseTime", [3600]); // 1 hour
    await ethers.provider.send("evm_mine", []);
    
    // Claim rewards
    await stakingContract.connect(user1).claimRewards(await token.getAddress());
    
    const pendingAfter = await stakingContract.getPendingRewards(user1.address, await token.getAddress());
    expect(pendingAfter).to.equal(0);
  });
});