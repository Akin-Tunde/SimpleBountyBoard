// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract SimpleBountyBoard {
    address public immutable owner;
    uint256 public bountyCount;

    struct Bounty {
        address creator;
        uint96 reward;
        address winner;
        string title;
    }

    struct Solution {
        address solver;
        string solutionURI;
    }

    mapping(uint256 => Bounty) public bounties;
    mapping(uint256 => Solution[]) public solutions;

    event BountyCreated(uint256 indexed id, address indexed creator, uint96 reward, string title);
    event SolutionSubmitted(uint256 indexed bountyId, address indexed solver, string uri);
    event WinnerSelected(uint256 indexed bountyId, address indexed winner);
    event RewardClaimed(uint256 indexed bountyId, address indexed winner, uint96 reward);

    constructor() {
        owner = msg.sender;
    }

    function createBounty(string calldata _title) external payable {
        require(msg.value > 0, "Reward required");

        unchecked {
            ++bountyCount;
        }

        bounties[bountyCount] = Bounty({
            creator: msg.sender,
            reward: uint96(msg.value),
            winner: address(0),
            title: _title
        });

        emit BountyCreated(bountyCount, msg.sender, uint96(msg.value), _title);
    }

    function submitSolution(uint256 _id, string calldata _solutionURI) external {
        require(_id > 0 && _id <= bountyCount, "Invalid bounty");
        require(bounties[_id].winner == address(0), "Bounty already closed");

        solutions[_id].push(Solution({
            solver: msg.sender,
            solutionURI: _solutionURI
        }));

        emit SolutionSubmitted(_id, msg.sender, _solutionURI);
    }

    function selectWinner(uint256 _id, uint256 _solutionIndex) external {
        Bounty storage bounty = bounties[_id];
        require(msg.sender == bounty.creator, "Not bounty creator");
        require(bounty.winner == address(0), "Winner already selected");
        require(_solutionIndex < solutions[_id].length, "Invalid solution");

        bounty.winner = solutions[_id][_solutionIndex].solver;

        emit WinnerSelected(_id, bounty.winner);
    }

    function claimReward(uint256 _id) external {
        Bounty storage bounty = bounties[_id];
        require(msg.sender == bounty.winner, "Not winner");
        uint96 amount = bounty.reward;
        require(amount > 0, "Already claimed");

        bounty.reward = 0;
        payable(msg.sender).transfer(amount);

        emit RewardClaimed(_id, msg.sender, amount);
    }

    function getSolution(uint256 _id, uint256 _index) external view returns (address, string memory) {
        Solution storage sol = solutions[_id][_index];
        return (sol.solver, sol.solutionURI);
    }

    function getSolutionCount(uint256 _id) external view returns (uint256) {
        return solutions[_id].length;
    }
}
