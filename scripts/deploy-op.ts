import { network } from "hardhat";

async function main() {
  const { ethers } = await network.connect({
    network: "hardhatOp",
    chainType: "op",
  });

  console.log("Deploying MultiTokenStaking contract using the OP chain type");

  const [deployer] = await ethers.getSigners();
  console.log("Deploying with account:", deployer.address);

  console.log("Deploying L2 contract...");
  const MultiTokenStaking = await ethers.getContractFactory("MultiTokenStaking");
  
  // REMOVE deployer.address parameter - constructor takes no arguments
  const stakingContract = await MultiTokenStaking.deploy();
  
  await stakingContract.waitForDeployment();
  const contractAddress = await stakingContract.getAddress();

  console.log("MultiTokenStaking deployed successfully to:", contractAddress);
  console.log("Transaction hash:", stakingContract.deploymentTransaction()?.hash);
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });