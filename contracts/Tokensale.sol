// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

// Import interface của ERC20
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract TokenSale {
    IERC20 public token; // Địa chỉ của token MTK
    uint256 public rate; // Tỷ giá: 1 ETH = ? token (vd: 1 ETH = 1000 MTK)
    address payable public wallet; // Ví nhận ETH

    // Sự kiện khi ai đó mua
    event TokensPurchased(
        address indexed purchaser,
        address indexed beneficiary,
        uint256 value,
        uint256 amount
    );

    constructor(IERC20 _token, uint256 _rate, address payable _wallet) {
        require(address(_token) != address(0), "Token address cannot be zero");
        require(_rate > 0, "Rate must be greater than zero");
        require(_wallet != address(0), "Wallet address cannot be zero");

        token = _token;
        rate = _rate;
        wallet = _wallet;
    }

    // Hàm để mua token
    function buyTokens() public payable {
        require(msg.value > 0, "You must send some Ether");

        // Tính toán số token để mua
        uint256 amountToBuy = msg.value * rate;

        // Kiểm tra xem contract này có đủ token để bán không
        uint256 contractBalance = token.balanceOf(address(this));
        require(contractBalance >= amountToBuy, "Contract does not have enough tokens");

        // Chuyển token cho người mua
        token.transfer(msg.sender, amountToBuy);

        // Chuyển ETH nhận được về ví chủ
        wallet.transfer(msg.value);

        // Phát sự kiện
        emit TokensPurchased(msg.sender, msg.sender, msg.value, amountToBuy);
    }

    // Hàm fallback để nhận ETH
    receive() external payable {
        buyTokens();
    }
}
