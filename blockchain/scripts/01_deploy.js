const hre = require("hardhat");
const fs = require("fs");
const path = require("path");

async function main() {
  const Registry = await hre.ethers.getContractFactory("Registry");
  console.log("🚀 Deploying Registry...");

  const registry = await Registry.deploy();
  await registry.waitForDeployment();
  const registryAddress = await registry.getAddress();

  // ✅ Get tx hash manually — guaranteed
  const txHash = registry.deploymentTransaction().hash;

  // ✅ Fetch receipt manually (works for all versions)
  const receipt = await hre.ethers.provider.getTransactionReceipt(txHash);

  // use gasPrice fallback if effectiveGasPrice undefined
  const gasUsed = receipt.gasUsed ?? 0n;
  const gasPrice = receipt.effectiveGasPrice ?? receipt.gasPrice ?? 0n;

  // multiply safely as BigInt
  const totalCost = BigInt(gasUsed) * BigInt(gasPrice);
  const formattedCost = hre.ethers.formatEther(totalCost);

  console.log("✅ Registry deployed at:", registryAddress);
  console.log("🔗 Tx hash:", txHash);
  console.log("⛽ Gas used:", gasUsed.toString());
  console.log("💰 Deployment cost:", formattedCost, "ETH");

  updateEnv("REGISTRY_ADDR", registryAddress);
}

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
  console.log(`✅ Updated ${key} in .env`);
}

main().catch((error) => {
  console.error("❌ Error:", error);
  process.exit(1);
});
