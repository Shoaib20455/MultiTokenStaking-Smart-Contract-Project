// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract MultiTokenStaking is ERC20, Ownable {
    
    struct UserInfo {
        uint256 amount;
        uint256 rewardDebt;
    }
    
    struct TokenInfo {
        bool enabled;
        uint256 totalStaked;
        uint256 rewardRate;
        uint256 accRewardPerShare;
        uint256 lastUpdateTime;
    }
    
    mapping(address => TokenInfo) public tokens;
    mapping(address => mapping(address => UserInfo)) public users;
    
    event Staked(address user, address token, uint256 amount);
    event RewardClaimed(address user, address token, uint256 reward);
    
    constructor() ERC20("StakingRewards", "STR") Ownable(msg.sender) {}
    
    // 1. ADMIN CAN ADD TOKENS
    function addToken(address token, uint256 rewardRate) external onlyOwner {
        require(!tokens[token].enabled, "Already added");
        tokens[token] = TokenInfo({
            enabled: true,
            totalStaked: 0,
            rewardRate: rewardRate,
            accRewardPerShare: 0,
            lastUpdateTime: block.timestamp
        });
    }
    
    // 2. USERS CAN STAKE TOKENS
    function stake(address token, uint256 amount) external {
        require(tokens[token].enabled, "Token not supported");
        require(amount > 0, "Invalid amount");
        
        _updateRewards(token);
        
        ERC20(token).transferFrom(msg.sender, address(this), amount);
        
        UserInfo storage user = users[msg.sender][token];
        
        if (user.amount > 0) {
            uint256 pending = (user.amount * tokens[token].accRewardPerShare) / 1e18 - user.rewardDebt;
            if (pending > 0) {
                _mint(msg.sender, pending);
            }
        }
        
        user.amount += amount;
        user.rewardDebt = (user.amount * tokens[token].accRewardPerShare) / 1e18;
        tokens[token].totalStaked += amount;
        
        emit Staked(msg.sender, token, amount);
    }
    
    // 3. USERS CAN CLAIM REWARDS
    function claimRewards(address token) external {
        require(tokens[token].enabled, "Token not supported");
        
        _updateRewards(token);
        
        UserInfo storage user = users[msg.sender][token];
        require(user.amount > 0, "No staked tokens");
        
        uint256 pending = (user.amount * tokens[token].accRewardPerShare) / 1e18 - user.rewardDebt;
        require(pending > 0, "No rewards");
        
        user.rewardDebt = (user.amount * tokens[token].accRewardPerShare) / 1e18;
        _mint(msg.sender, pending);
        
        emit RewardClaimed(msg.sender, token, pending);
    }
    
    function _updateRewards(address token) internal {
        TokenInfo storage tokenInfo = tokens[token];
        
        if (tokenInfo.totalStaked > 0) {
            uint256 timePassed = block.timestamp - tokenInfo.lastUpdateTime;
            if (timePassed > 0) {
                uint256 rewards = timePassed * tokenInfo.rewardRate;
                tokenInfo.accRewardPerShare += (rewards * 1e18) / tokenInfo.totalStaked;
                tokenInfo.lastUpdateTime = block.timestamp;
            }
        }
    }
    
    function getPendingRewards(address user, address token) external view returns (uint256) {
        if (!tokens[token].enabled || users[user][token].amount == 0) {
            return 0;
        }
        
        TokenInfo memory tokenInfo = tokens[token];
        UserInfo memory userInfo = users[user][token];
        
        uint256 currentAccRewardPerShare = tokenInfo.accRewardPerShare;
        if (tokenInfo.totalStaked > 0) {
            uint256 timePassed = block.timestamp - tokenInfo.lastUpdateTime;
            uint256 rewards = timePassed * tokenInfo.rewardRate;
            currentAccRewardPerShare += (rewards * 1e18) / tokenInfo.totalStaked;
        }
        
        return (userInfo.amount * currentAccRewardPerShare) / 1e18 - userInfo.rewardDebt;
    }
}