// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "hardhat/console.sol";

contract MyERC20Token {
    // Thông tin cơ bản của token
    string public name = "My Hardhat Token";
    string public symbol = "MHT";
    uint8 public decimals = 18; // số chữ số thập phân
    uint256 public totalSupply = 1000000 * 10 ** uint256(decimals);

    // Địa chỉ chủ sở hữu
    address public owner;

    // mapping lưu số dư của từng địa chỉ
    mapping(address => uint256) private balances;

    // mapping lưu allowance: ai được quyền tiêu bao nhiêu từ ví của ai
    mapping(address => mapping(address => uint256)) private allowances;

    // Sự kiện ERC-20 chuẩn
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    constructor() {
        owner = msg.sender;
        balances[msg.sender] = totalSupply;
    }

    /**
     * Trả về số dư của 1 tài khoản
     */
    function balanceOf(address account) external view returns (uint256) {
        return balances[account];
    }

    /**
     * Chuyển token từ msg.sender đến địa chỉ khác
     */
    function transfer(address to, uint256 amount) external returns (bool) {
        require(to != address(0), "Invalid address");
        require(balances[msg.sender] >= amount, "Not enough tokens");

        balances[msg.sender] -= amount;
        balances[to] += amount;

        emit Transfer(msg.sender, to, amount);
        console.log("Transfer %s tokens from %s to %s", amount, msg.sender, to);
        return true;
    }

    /**
     * Cho phép spender tiêu token từ tài khoản của caller
     */
    function approve(address spender, uint256 amount) external returns (bool) {
        require(spender != address(0), "Invalid address");

        allowances[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    /**
     * Trả về allowance: spender được tiêu bao nhiêu từ owner
     */
    function allowance(address _owner, address spender) external view returns (uint256) {
        return allowances[_owner][spender];
    }

    /**
     * Chuyển token thay mặt cho người khác
     * (cần phải được approve trước)
     */
    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        require(to != address(0), "Invalid address");
        require(balances[from] >= amount, "Not enough tokens");
        require(allowances[from][msg.sender] >= amount, "Allowance exceeded");

        balances[from] -= amount;
        balances[to] += amount;
        allowances[from][msg.sender] -= amount;

        emit Transfer(from, to, amount);
        return true;
    }
}
