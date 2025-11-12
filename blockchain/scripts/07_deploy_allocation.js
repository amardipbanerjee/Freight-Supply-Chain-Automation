const hre = require("hardhat");
const fs = require("fs");
const path = require("path");
require("dotenv").config();

async function main() {
  const REGISTRY_ADDR = process.env.REGISTRY_ADDR;
  if (!REGISTRY_ADDR) throw new Error("❌ REGISTRY_ADDR not found in .env");

  console.log("🚀 Deploying AllocationRegistry using registry:", REGISTRY_ADDR);

  const Allocation = await hre.ethers.getContractFactory("AllocationRegistry");
  const alloc = await Allocation.deploy(REGISTRY_ADDR);
  await alloc.waitForDeployment();

  const address = await alloc.getAddress();

  // ✅ safer tx + receipt handling for all environments
  const txHash = alloc.deploymentTransaction().hash;
  const receipt = await hre.ethers.provider.getTransactionReceipt(txHash);

  const gasUsed = receipt.gasUsed ?? 0n;
  const gasPrice = receipt.effectiveGasPrice ?? receipt.gasPrice ?? 0n;
  const totalCost = BigInt(gasUsed) * BigInt(gasPrice);
  const formattedCost = hre.ethers.formatEther(totalCost);

  console.log("✅ AllocationRegistry deployed at:", address);
  console.log("🔗 Tx hash:", txHash);
  console.log("⛽ Gas used:", gasUsed.toString());
  console.log("💰 Deployment cost:", formattedCost, "ETH");

  updateEnv("ALLOCATION_REGISTRY_ADDR", address);
}

// --- Helper: append or update .env key/value ---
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

main().catch((e) => {
  console.error("❌ Error:", e);
  process.exit(1);
});
