const hre = require("hardhat");
const fs = require("fs");
const path = require("path");
require("dotenv").config();

async function main() {
  const deployer = (await hre.ethers.getSigners())[0];
  console.log("🚀 Deployer:", deployer.address);

  const REGISTRY_ADDR = process.env.REGISTRY_ADDR;
  if (!REGISTRY_ADDR) throw new Error("❌ REGISTRY_ADDR not found in .env");

  // Helper: deploy + log + update .env
  async function deployAndLog(name, savename, ...args) {
    const Factory = await hre.ethers.getContractFactory(name);
    console.log(`\n📦 Deploying ${name}...`);

    const contract = await Factory.deploy(...args);
    await contract.waitForDeployment();
    const address = await contract.getAddress();

    // ✅ safer transaction + receipt fetching
    const txHash = contract.deploymentTransaction().hash;
    const receipt = await hre.ethers.provider.getTransactionReceipt(txHash);

    const gasUsed = receipt.gasUsed ?? 0n;
    const gasPrice = receipt.effectiveGasPrice ?? receipt.gasPrice ?? 0n;
    const totalCost = BigInt(gasUsed) * BigInt(gasPrice);
    const formattedCost = hre.ethers.formatEther(totalCost);

    console.log(`✅ ${name} deployed at: ${address}`);
    console.log(`🔗 Tx hash: ${txHash}`);
    console.log(`⛽ Gas used: ${gasUsed.toString()}`);
    console.log(`💰 Deployment cost: ${formattedCost} ETH`);

    updateEnv(`${savename.toUpperCase()}_ADDR`, address);
  }

  // Helper: update .env
  function updateEnv(key, value) {
    const envPath = path.resolve(__dirname, "../.env");
    let content = "";
    if (fs.existsSync(envPath)) {
      content = fs.readFileSync(envPath, "utf8");
      const regex = new RegExp(`^${key}=.*$`, "m");
      if (regex.test(content)) {
        content = content.replace(regex, `${key}=${value}`);
      } else {
        content += `\n${key}=${value}`;
      }
    } else {
      content = `${key}=${value}`;
    }
    fs.writeFileSync(envPath, content);
    console.log(`📝 Updated ${key} in .env`);
  }

  // --- Deploy sequence ---
  await deployAndLog("PortRegistry", "PORT_REGISTRY", REGISTRY_ADDR);
  await deployAndLog("DepotRegistry", "DEPOT_REGISTRY", REGISTRY_ADDR);
  await deployAndLog("ContainerRegistry", "CONTAINER_REGISTRY", REGISTRY_ADDR);

  console.log("\n🎯 All contracts deployed successfully!");
}

main().catch((error) => {
  console.error("❌ Error during deployment:", error);
  process.exit(1);
});
