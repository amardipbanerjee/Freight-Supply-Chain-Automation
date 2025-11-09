// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./interfaces/IRegistry.sol";

/// @title DepotRegistry
/// @notice Register depots (code, available TEU, container type) and update stock.
contract DepotRegistry {
    IRegistry public registry;
    address public owner;
    uint256 public nextId;

    enum Role { None, Exporter, FreightForwarder, NVOCC, VOCC, Admin }

    struct Depot {
        uint256 id;
        string code;
        string containerType;
        uint256 availableTEU;
        uint256 storageCostPerTEU;
        bool active;
    }

    mapping(uint256 => Depot) public depots;
    mapping(string => uint256) public depotCodeToId;

    event DepotRegistered(uint256 indexed id, string code, uint256 availableTEU);
    event DepotUpdated(uint256 indexed id, uint256 availableTEU, bool active);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    modifier onlyAdminOrNVOCC() {
        uint8 r = registry.getRole(msg.sender);
        require(r == uint8(Role.NVOCC) || r == uint8(Role.Admin), "Not NVOCC/Admin");
        _;
    }

    constructor(address _registry) {
        registry = IRegistry(_registry);
        owner = msg.sender;
        nextId = 1;
    }

    function registerDepot(string calldata _code, string calldata _containerType, uint256 _availableTEU, uint256 _storageCost) external onlyAdminOrNVOCC returns (uint256) {
        require(depotCodeToId[_code] == 0, "Depot exists");
        uint256 id = nextId++;
        depots[id] = Depot(id, _code, _containerType, _availableTEU, _storageCost, true);
        depotCodeToId[_code] = id;
        emit DepotRegistered(id, _code, _availableTEU);
        return id;
    }

    function updateDepotStock(uint256 _id, uint256 _availableTEU) external onlyAdminOrNVOCC {
        Depot storage d = depots[_id];
        require(d.id != 0, "Unknown depot");
        d.availableTEU = _availableTEU;
        emit DepotUpdated(_id, _availableTEU, d.active);
    }

    function getDepotIdByCode(string calldata _code) external view returns (uint256) {
        return depotCodeToId[_code];
    }
}
