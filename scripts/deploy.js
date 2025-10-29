const { ethers } = require("hardhat");

async function main() {
  const Token = await ethers.getContractFactory("MyERC20Token");
  const token = await Token.deploy();         // Deploy contract
  await token.waitForDeployment();            // ✅ Thay thế cho .deployed()

  console.log("Token deployed to:", await token.getAddress());
}


const hre = require("hardhat");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying contracts with the account:", deployer.address);

  // === 1. DEPLOY TOKEN (MTK) ===
  const tokenContractName = "MyERC20Token";
  const token = await hre.ethers.deployContract(tokenContractName, []);
  await token.waitForDeployment();
  const tokenAddress = await token.getAddress();
  console.log(`MyERC20Token (MTK) deployed to: ${tokenAddress}`);

  // === 2. DEPLOY TOKEN SALE ===
  const saleContractName = "TokenSale";
  const rate = 1000; // Tỷ giá: 1 ETH = 1000 MTK
  
  const tokenSale = await hre.ethers.deployContract(saleContractName, [
    tokenAddress, // Địa chỉ token MTK
    rate,         // Tỷ giá
    deployer.address // Ví nhận ETH (chính là ví deployer)
  ]);
  await tokenSale.waitForDeployment();
  const saleAddress = await tokenSale.getAddress();
  console.log(`TokenSale contract deployed to: ${saleAddress}`);

  // === 3. NẠP TOKEN VÀO CONTRACT SALE ===
  // Chuyển 50% tổng cung (ví dụ: 500,000 MTK) cho contract TokenSale
  const totalSupply = await token.totalSupply();
  const saleFundAmount = totalSupply / 2n; // 2n là BigInt cho 2

  console.log(`Funding TokenSale contract with ${hre.ethers.formatEther(saleFundAmount)} MTK...`);
  
  const tx = await token.transfer(saleAddress, saleFundAmount);
  await tx.wait();
  
  console.log("Funding complete!");
  console.log(`Owner balance: ${hre.ethers.formatEther(await token.balanceOf(deployer.address))} MTK`);
  console.log(`Sale contract balance: ${hre.ethers.formatEther(await token.balanceOf(saleAddress))} MTK`);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
