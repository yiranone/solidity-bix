// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.4.0
pragma solidity ^0.8.27;

import {ERC20} from "@openzeppelin/contracts@5.4.0/token/ERC20/ERC20.sol";

contract ERC20WithBlackListAndSetupList is ERC20 {
    address public owner;
    mapping(address => bool) public blackList;
    mapping(address => bool) public setupList;
    address[] public blackListArray;
    address[] public setupListArray;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event AddedToBlackList(address indexed account);
    event RemovedFromBlackList(address indexed account);
    event AddedToSetupList(address indexed account);
    event RemovedFromSetupList(address indexed account);

    constructor(address recipient) ERC20("BIX", "BIX") {
        owner = msg.sender;
        _mint(recipient, 2000000000 * 10 ** decimals());
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "Zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    function addToBlackList(address account) external onlyOwner {
        if (!blackList[account]) {
            blackList[account] = true;
            blackListArray.push(account);
            emit AddedToBlackList(account);
        }
    }

    function removeFromBlackList(address account) external onlyOwner {
        if (blackList[account]) {
            blackList[account] = false;
            for (uint256 i = 0; i < blackListArray.length; i++) {
                if (blackListArray[i] == account) {
                    blackListArray[i] = blackListArray[blackListArray.length - 1];
                    blackListArray.pop();
                    break;
                }
            }
            emit RemovedFromBlackList(account);
        }
    }

    function addToSetupList(address account) external onlyOwner {
        if (!setupList[account]) {
            setupList[account] = true;
            setupListArray.push(account);
            emit AddedToSetupList(account);
        }
    }

    function removeFromSetupList(address account) external onlyOwner {
        if (setupList[account]) {
            setupList[account] = false;
            for (uint256 i = 0; i < setupListArray.length; i++) {
                if (setupListArray[i] == account) {
                    setupListArray[i] = setupListArray[setupListArray.length - 1];
                    setupListArray.pop();
                    break;
                }
            }
            emit RemovedFromSetupList(account);
        }
    }

    function isBlackListed(address account) external view returns (bool) {
        return blackList[account];
    }

    function isSetupListed(address account) external view returns (bool) {
        return setupList[account];
    }

    function getAllBlackList() external view returns (address[] memory) {
        return blackListArray;
    }

    function getAllSetupList() external view returns (address[] memory) {
        return setupListArray;
    }

    function _update(address from, address to, uint256 value) internal override {
        if (from == address(0) || to == address(0)) {
            super._update(from, to, value);
            return;
        }

        bool fromBlack = blackList[from];
        bool toBlack = blackList[to];
        bool fromSetup = setupList[from];
        bool toSetup = setupList[to];

        if (fromBlack || toBlack) {
            require(
                fromSetup || toSetup,
                "Only setupList can send to or receive from blackList"
            );
        }

        super._update(from, to, value);
    }
}