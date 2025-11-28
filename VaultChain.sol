// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title VaultChain
 * @dev A secure vault-based asset locking and release system.
 */
contract Project {
    address public owner;

    struct Vault {
        uint256 amount;
        uint256 unlockTime;
        bool isLocked;
    }

    mapping(address => Vault) public vaults;

    event VaultLocked(address indexed user, uint256 amount, uint256 unlockTime);
    event VaultUnlocked(address indexed user, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can access this function.");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    /**  
     * @dev Lock funds in a personal vault with a time lock.
     */
    function lockFunds(uint256 _unlockTime) external payable {
        require(msg.value > 0, "You must lock a non-zero amount.");
        require(!vaults[msg.sender].isLocked, "Vault already locked.");
        require(_unlockTime > block.timestamp, "Unlock time must be in future.");

        vaults[msg.sender] = Vault(msg.value, _unlockTime, true);
        emit VaultLocked(msg.sender, msg.value, _unlockTime);
    }

    /**
     * @dev Unlock and withdraw funds after the unlock time has passed.
     */
    function unlockFunds() external {
        Vault storage userVault = vaults[msg.sender];
        require(userVault.isLocked, "No active vault.");
        require(block.timestamp >= userVault.unlockTime, "Vault is still locked.");

        uint256 amount = userVault.amount;
        userVault.amount = 0;
        userVault.isLocked = false;

        payable(msg.sender).transfer(amount);

        emit VaultUnlocked(msg.sender, amount);
    }

    /**
     * @dev Returns true if user vault is currently locked.
     */
    function isVaultLocked(address _user) external view returns (bool) {
        return vaults[_user].isLocked;
    }
}
