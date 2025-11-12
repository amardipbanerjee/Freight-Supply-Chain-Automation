const hre = require("hardhat");
const fs = require("fs");
const path = require("path");
require("dotenv").config();

async function main() {
  const REGISTRY_ADDR = process.env.REGISTRY_ADDR;
  if (!REGISTRY_ADDR) throw new Error("❌ REGISTRY_ADDR missing in .env");

  console.log("🚀 Deploying ExporterData using registry:", REGISTRY_ADDR);

  const ExporterData = await hre.ethers.getContractFactory("ExporterData");
  const exporterData = await ExporterData.deploy(REGISTRY_ADDR);
  await exporterData.waitForDeployment();

  const address = await exporterData.getAddress();

  // ✅ safer tx + receipt handling (works on all versions)
  const txHash = exporterData.deploymentTransaction().hash;
  const receipt = await hre.ethers.provider.getTransactionReceipt(txHash);

  const gasUsed = receipt.gasUsed ?? 0n;
  const gasPrice = receipt.effectiveGasPrice ?? receipt.gasPrice ?? 0n;
  const totalCost = BigInt(gasUsed) * BigInt(gasPrice);
  const formattedCost = hre.ethers.formatEther(totalCost);

  console.log("✅ ExporterData deployed at:", address);
  console.log("🔗 Tx hash:", txHash);
  console.log("⛽ Gas used:", gasUsed.toString());
  console.log("💰 Deployment cost:", formattedCost, "ETH");

  updateEnv("EXPORTER_CONTRACT_ADDR", address);
}

// --- Helper to append / update .env ---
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
