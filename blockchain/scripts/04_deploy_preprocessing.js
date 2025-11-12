const hre = require("hardhat");
const fs = require("fs");
const path = require("path");
require("dotenv").config();

async function main() {
  const REGISTRY_ADDR = process.env.REGISTRY_ADDR;
  if (!REGISTRY_ADDR) throw new Error("❌ REGISTRY_ADDR not found in .env");

  console.log(
    "🚀 Deploying PreprocessingRegistry using registry:",
    REGISTRY_ADDR
  );

  const PreprocessingRegistry = await hre.ethers.getContractFactory(
    "PreprocessingRegistry"
  );
  const preproc = await PreprocessingRegistry.deploy(REGISTRY_ADDR);
  await preproc.waitForDeployment();

  const address = await preproc.getAddress();

  // ✅ safer transaction + receipt handling
  const txHash = preproc.deploymentTransaction().hash;
  const receipt = await hre.ethers.provider.getTransactionReceipt(txHash);

  const gasUsed = receipt.gasUsed ?? 0n;
  const gasPrice = receipt.effectiveGasPrice ?? receipt.gasPrice ?? 0n;
  const totalCost = BigInt(gasUsed) * BigInt(gasPrice);
  const formattedCost = hre.ethers.formatEther(totalCost);

  console.log("✅ PreprocessingRegistry deployed at:", address);
  console.log("🔗 Tx hash:", txHash);
  console.log("⛽ Gas used:", gasUsed.toString());
  console.log("💰 Deployment cost:", formattedCost, "ETH");

  updateEnv("PREPROCESSING_CONTRACT_ADDR", address);
}

// --- Helper to update .env ---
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

main().catch((error) => {
  console.error("❌ Error:", error);
  process.exit(1);
});
