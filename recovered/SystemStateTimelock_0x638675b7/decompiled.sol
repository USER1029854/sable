// SPDX-License-Identifier: MIT
pragma solidity >=0.8.0;

/// @title            Decompiled Contract
/// @author           Jonathan Becker <jonathan@jbecker.dev>
/// @custom:version   heimdall-rs v0.9.2
///
/// @notice           This contract was decompiled using the heimdall-rs decompiler.
///                     It was generated directly by tracing the EVM opcodes from this contract.
///                     As a result, it may not compile or even be valid solidity code.
///                     Despite this, it should be obvious what each function does. Overall
///                     logic should have been preserved throughout decompiling.
///
/// @custom:github    You can find the open-source decompiler here:
///                       https://heimdall.rs

contract DecompiledContract {
    uint256 public constant EXECUTOR_ROLE = 98000044157878832781944757495361276626637910055170698760462820323238064070243;
    uint256 public constant DEFAULT_ADMIN_ROLE = 0;
    uint256 public constant TIMELOCK_ADMIN_ROLE = 43126774226244033006832589014034213624960011019409197936711398882922016828581;
    uint256 public constant PROPOSER_ROLE = 79880299296705742699333642239210630756328524875623738728757137919097174072513;
    
    mapping(bytes32 => bytes32) storage_map_o;
    mapping(bytes32 => bytes32) storage_map_f;
    mapping(bytes32 => bytes32) storage_map_d;
    mapping(bytes32 => bytes32) storage_map_h;
    mapping(bytes32 => bytes32) storage_map_a;
    mapping(bytes32 => bytes32) storage_map_g;
    mapping(bytes32 => bytes32) storage_map_q;
    mapping(bytes32 => bytes32) storage_map_j;
    uint256 public getMinDelay;
    uint256 storage_map_n[storage_map_a[var_a] + 0xffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff];
    mapping(bytes32 => bytes32) storage_map_k;
    mapping(bytes32 => bytes32) storage_map_i;
    mapping(bytes32 => bytes32) storage_map_p;
    mapping(bytes32 => bytes32) storage_map_m;
    mapping(bytes32 => bytes32) storage_map_e;
    mapping(bytes32 => bytes32) storage_map_l;
    mapping(bytes32 => bytes32) storage_map_n;
    uint256 storage_map_f[storage_map_d[var_f] + 0xffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff];
    mapping(bytes32 => bytes32) storage_map_c;
    
    event CallScheduled(bytes32, uint256, address, uint256, bytes, bytes32, uint256);
    event MinDelayChange(uint256, uint256);
    event RoleRevoked(bytes32, address, address);
    event CallExecuted(bytes32, uint256, address, uint256, bytes);
    event Cancelled(bytes32);
    event RoleGranted(bytes32, address, address);
    
    /// @custom:selector    0x13bc9f20
    /// @custom:signature   isOperationReady(bytes32 arg0) public view returns (bool)
    /// @param              arg0 ["uint256", "bytes32", "int256"]
    function isOperationReady(bytes32 arg0) public view returns (bool) {
        uint256 var_a = arg0;
        require(!storage_map_a[var_a] > 0x01);
        return !(storage_map_a[var_a] > block.timestamp);
        return !(!storage_map_a[var_a] > 0x01);
    }
    
    /// @custom:selector    0x01d5062a
    /// @custom:signature   Unresolved_01d5062a(address arg0, uint256 arg1, uint256 arg2, uint256 arg3, uint256 arg4, uint256 arg5) public
    /// @param              arg0 ["address", "uint160", "bytes20", "int160"]
    /// @param              arg1 ["uint256", "bytes32", "int256"]
    /// @param              arg2 ["uint256", "bytes32", "int256"]
    /// @param              arg3 ["uint256", "bytes32", "int256"]
    /// @param              arg4 ["uint256", "bytes32", "int256"]
    /// @param              arg5 ["uint256", "bytes32", "int256"]
    function Unresolved_01d5062a(address arg0, uint256 arg1, uint256 arg2, uint256 arg3, uint256 arg4, uint256 arg5) public {
        require(arg0 == (address(arg0)));
        require(!arg2 > 0xffffffffffffffff);
        require(!(arg2) > 0xffffffffffffffff);
        address var_b = address(msg.sender);
        require(storage_map_c[var_b], "TimelockController: operation already scheduled");
        require(storage_map_c[var_b], "TimelockController: operation already scheduled");
        var_b = keccak256(var_n);
        require(!(storage_map_c[var_b] > 0), "TimelockController: operation already scheduled");
        require(!(arg5 < getMinDelay), "TimelockController: insufficient delay");
        require(!((arg5 + block.timestamp) < block.timestamp), "SafeMath: addition overflow");
        var_b = keccak256(var_n);
        storage_map_c[var_b] = arg5 + block.timestamp;
        emit CallScheduled(keccak256(var_n), 0, address(arg0), arg1, 0xa0, arg3, arg5, (arg2));
    }
    
    /// @custom:selector    0x8065657f
    /// @custom:signature   Unresolved_8065657f(address arg0, uint256 arg1, uint256 arg2, uint256 arg3, uint256 arg4) public pure returns (uint256)
    /// @param              arg0 ["address", "uint160", "bytes20", "int160"]
    /// @param              arg1 ["uint256", "bytes32", "int256"]
    /// @param              arg2 ["uint256", "bytes32", "int256"]
    /// @param              arg3 ["uint256", "bytes32", "int256"]
    /// @param              arg4 ["uint256", "bytes32", "int256"]
    function Unresolved_8065657f(address arg0, uint256 arg1, uint256 arg2, uint256 arg3, uint256 arg4) public pure returns (uint256) {
        require(arg0 == (address(arg0)));
        require(!arg2 > 0xffffffffffffffff);
        require(!(arg2) > 0xffffffffffffffff);
        return keccak256(var_k);
    }
    
    /// @custom:selector    0x36568abe
    /// @custom:signature   renounceRole(bytes32 arg0, address arg1) public
    /// @param              arg0 ["uint256", "bytes32", "int256"]
    /// @param              arg1 ["address", "uint160", "bytes20", "int160"]
    function renounceRole(bytes32 arg0, address arg1) public {
        require(arg1 == (address(arg1)));
        require(address(arg1) == (address(msg.sender)), "AccessControl: can only renounce roles for self");
        var_f = address(arg1);
        require(!storage_map_d[var_f]);
        require((storage_map_d[var_f] + 0xffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff) < storage_map_d[var_f]);
        var_f = keccak256(var_f);
        require((storage_map_d[var_f] + 0xffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff) < (storage_map_e[var_f]));
        var_f = 0 + keccak256(var_f);
        storage_map_f[storage_map_d[var_f] + 0xffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff] = storage_map_g[var_f];
        var_f = storage_map_h[var_f];
        storage_map_d[var_f] = (storage_map_d[var_f] + 0xffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff) + 0x01;
        require(storage_map_d[var_f]);
        var_f = keccak256(var_f);
        storage_map_i[var_f] = 0;
        storage_map_d[var_f] = storage_map_d[var_f] - 0x01;
        var_f = address(arg1);
        storage_map_d[var_f] = 0;
        require(!0x01);
        emit RoleRevoked(arg0, address(arg1), address(msg.sender));
        require(!0);
        emit RoleRevoked(arg0, address(arg1), address(msg.sender));
    }
    
    /// @custom:selector    0x31d50750
    /// @custom:signature   isOperation(bytes32 arg0) public view returns (bool)
    /// @param              arg0 ["uint256", "bytes32", "int256"]
    function isOperation(bytes32 arg0) public view returns (bool) {
        uint256 var_a = arg0;
        return !(!storage_map_a[var_a] > 0);
    }
    
    /// @custom:selector    0xc4d252f5
    /// @custom:signature   cancel(bytes32 arg0) public
    /// @param              arg0 ["uint256", "bytes32", "int256"]
    function cancel(bytes32 arg0) public {
        address var_b = address(msg.sender);
        require(storage_map_c[var_b], "TimelockController: operation cannot be cancelled");
        require(storage_map_c[var_b], "TimelockController: operation cannot be cancelled");
        var_b = arg0;
        require(storage_map_c[var_b] > 0x01, "TimelockController: operation cannot be cancelled");
        var_b = arg0;
        storage_map_c[var_b] = 0;
        emit Cancelled(arg0);
    }
    
    /// @custom:selector    0x248a9ca3
    /// @custom:signature   getRoleAdmin(bytes32 arg0) public view returns (uint256)
    /// @param              arg0 ["uint256", "bytes32", "int256"]
    function getRoleAdmin(bytes32 arg0) public view returns (uint256) {
        uint256 var_a = arg0;
        return storage_map_j[var_a];
    }
    
    /// @custom:selector    0x2f2ff15d
    /// @custom:signature   grantRole(bytes32 arg0, address arg1) public
    /// @param              arg0 ["uint256", "bytes32", "int256"]
    /// @param              arg1 ["address", "uint160", "bytes20", "int160"]
    function grantRole(bytes32 arg0, address arg1) public {
        require(arg1 == (address(arg1)));
        var_a = address(msg.sender);
        require(storage_map_a[var_a], "AccessControl: sender must be an admin to grant");
        var_a = address(arg1);
        require(storage_map_a[var_a], "AccessControl: sender must be an admin to grant");
        require(!0, "AccessControl: sender must be an admin to grant");
        emit RoleGranted(arg0, address(arg1), address(msg.sender));
        storage_map_a[var_a] = 0x01 + storage_map_a[var_a];
        var_a = keccak256(var_a);
        storage_map_k[var_a] = address(arg1);
        var_a = address(arg1);
        storage_map_a[var_a] = storage_map_a[var_a];
        require(!0x01, "AccessControl: sender must be an admin to grant");
        emit RoleGranted(arg0, address(arg1), address(msg.sender));
        var_a = var_a;
    }
    
    /// @custom:selector    0x91d14854
    /// @custom:signature   hasRole(bytes32 arg0, address arg1) public view returns (bool)
    /// @param              arg0 ["uint256", "bytes32", "int256"]
    /// @param              arg1 ["address", "uint160", "bytes20", "int160"]
    function hasRole(bytes32 arg0, address arg1) public view returns (bool) {
        require(arg1 == (address(arg1)));
        var_a = address(arg1);
        return storage_map_a[var_a];
    }
    
    /// @custom:selector    0x134008d3
    /// @custom:signature   Unresolved_134008d3(address arg0, uint256 arg1, uint256 arg2, uint256 arg3, uint256 arg4) public payable
    /// @param              arg0 ["address", "uint160", "bytes20", "int160"]
    /// @param              arg1 ["uint256", "bytes32", "int256"]
    /// @param              arg2 ["uint256", "bytes32", "int256"]
    /// @param              arg3 ["uint256", "bytes32", "int256"]
    /// @param              arg4 ["uint256", "bytes32", "int256"]
    function Unresolved_134008d3(address arg0, uint256 arg1, uint256 arg2, uint256 arg3, uint256 arg4) public payable {
        require(arg0 == (address(arg0)));
        require(!arg2 > 0xffffffffffffffff);
        require(!(arg2) > 0xffffffffffffffff);
        address var_b = address(msg.sender);
        require(storage_map_c[var_b], "TimelockController: underlying transaction reverted");
        require(storage_map_c[var_b], "TimelockController: underlying transaction reverted");
        require(!arg3, "TimelockController: underlying transaction reverted");
        var_b = arg3;
        require(storage_map_c[var_b] == 0x01, "TimelockController: underlying transaction reverted");
        (bool success, bytes memory ret0) = address(arg0).transfer(arg1);
        require(ret0.length == 0, "TimelockController: underlying transaction reverted");
        emit CallExecuted(keccak256(var_w), 0, address(arg0), arg1, 0x60, (arg2));
        var_b = keccak256(var_w);
        require(!(storage_map_c[var_b] > 0x01), "TimelockController: operation is not ready");
        require(!(storage_map_c[var_b] > block.timestamp), "TimelockController: operation is not ready");
        var_b = keccak256(var_w);
        storage_map_c[var_b] = 0x01;
        require(storage_map_c[var_b] > 0x01, "TimelockController: operation is not ready");
        var_b = keccak256(var_w);
        storage_map_c[var_b] = 0x01;
        require(!arg3, "TimelockController: missing dependency");
    }
    
    /// @custom:selector    0xb1c5f427
    /// @custom:signature   Unresolved_b1c5f427(uint256 arg0, uint256 arg1) public pure
    /// @param              arg0 ["uint256", "bytes32", "int256"]
    /// @param              arg1 ["uint256", "bytes32", "int256"]
    function Unresolved_b1c5f427(uint256 arg0, uint256 arg1) public pure {
        require(!arg0 > 0xffffffffffffffff);
        require(!(arg0) > 0xffffffffffffffff);
        require(!arg1 > 0xffffffffffffffff);
    }
    
    /// @custom:selector    0xca15c873
    /// @custom:signature   getRoleMemberCount(bytes32 arg0) public view returns (uint256)
    /// @param              arg0 ["uint256", "bytes32", "int256"]
    function getRoleMemberCount(bytes32 arg0) public view returns (uint256) {
        uint256 var_a = arg0;
        return storage_map_a[var_a];
    }
    
    /// @custom:selector    0x584b153e
    /// @custom:signature   isOperationPending(bytes32 arg0) public view returns (bool)
    /// @param              arg0 ["uint256", "bytes32", "int256"]
    function isOperationPending(bytes32 arg0) public view returns (bool) {
        uint256 var_a = arg0;
        return !(!storage_map_a[var_a] > 0x01);
    }
    
    /// @custom:selector    0x2ab0f529
    /// @custom:signature   isOperationDone(bytes32 arg0) public view returns (bool)
    /// @param              arg0 ["uint256", "bytes32", "int256"]
    function isOperationDone(bytes32 arg0) public view returns (bool) {
        uint256 var_a = arg0;
        return !(!storage_map_a[var_a] == 0x01);
    }
    
    /// @custom:selector    0xd45c4435
    /// @custom:signature   getTimestamp(bytes32 arg0) public view returns (uint256)
    /// @param              arg0 ["uint256", "bytes32", "int256"]
    function getTimestamp(bytes32 arg0) public view returns (uint256) {
        uint256 var_a = arg0;
        return storage_map_a[var_a];
    }
    
    /// @custom:selector    0x9010d07c
    /// @custom:signature   getRoleMember(bytes32 arg0, uint256 arg1) public view returns (address)
    /// @param              arg0 ["uint256", "bytes32", "int256"]
    /// @param              arg1 ["uint256", "bytes32", "int256"]
    function getRoleMember(bytes32 arg0, uint256 arg1) public view returns (address) {
        uint256 var_a = arg0;
        uint256 var_b = 0;
        require(arg1 < storage_map_a[var_a], "EnumerableSet: index out of bounds");
        require(arg1 < (storage_map_l[var_a]), "EnumerableSet: index out of bounds");
        var_a = var_b + keccak256(var_a);
        return address(storage_map_m[var_a]);
    }
    
    /// @custom:selector    0x64d62353
    /// @custom:signature   updateDelay(uint256 arg0) public
    /// @param              arg0 ["uint256", "bytes32", "int256"]
    function updateDelay(uint256 arg0) public {
        require(address(this) == msg.sender, "TimelockController: caller must be timelock");
        emit MinDelayChange(getMinDelay, arg0);
        getMinDelay = arg0;
    }
    
    /// @custom:selector    0xd547741f
    /// @custom:signature   revokeRole(bytes32 arg0, address arg1) public
    /// @param              arg0 ["uint256", "bytes32", "int256"]
    /// @param              arg1 ["address", "uint160", "bytes20", "int160"]
    function revokeRole(bytes32 arg0, address arg1) public {
        require(arg1 == (address(arg1)));
        var_a = address(msg.sender);
        require(storage_map_a[var_a], "AccessControl: sender must be an admin to revoke");
        var_a = address(arg1);
        require(!storage_map_a[var_a], "AccessControl: sender must be an admin to revoke");
        require((storage_map_a[var_a] + 0xffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff) < storage_map_a[var_a], "AccessControl: sender must be an admin to revoke");
        var_a = keccak256(var_a);
        require((storage_map_a[var_a] + 0xffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff) < (storage_map_l[var_a]), "AccessControl: sender must be an admin to revoke");
        var_a = 0 + keccak256(var_a);
        storage_map_n[storage_map_a[var_a] + 0xffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff] = storage_map_o[var_a];
        var_a = storage_map_p[var_a];
        storage_map_a[var_a] = (storage_map_a[var_a] + 0xffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff) + 0x01;
        require(storage_map_a[var_a], "AccessControl: sender must be an admin to revoke");
        var_a = keccak256(var_a);
        storage_map_q[var_a] = 0;
        storage_map_a[var_a] = storage_map_a[var_a] - 0x01;
        var_a = address(arg1);
        storage_map_a[var_a] = 0;
        require(!0x01, "AccessControl: sender must be an admin to revoke");
        emit RoleRevoked(arg0, address(arg1), address(msg.sender));
        require(!0, "AccessControl: sender must be an admin to revoke");
        emit RoleRevoked(arg0, address(arg1), address(msg.sender));
        var_a = var_a;
    }
    
    /// @custom:selector    0x8f2a0bb0
    /// @custom:signature   Unresolved_8f2a0bb0(uint256 arg0, uint256 arg1) public pure
    /// @param              arg0 ["uint256", "bytes32", "int256"]
    /// @param              arg1 ["uint256", "bytes32", "int256"]
    function Unresolved_8f2a0bb0(uint256 arg0, uint256 arg1) public pure {
        require(!arg0 > 0xffffffffffffffff);
        require(!(arg0) > 0xffffffffffffffff);
        require(!arg1 > 0xffffffffffffffff);
    }
    
    /// @custom:selector    0xe38335e5
    /// @custom:signature   Unresolved_e38335e5(uint256 arg0, uint256 arg1) public pure
    /// @param              arg0 ["uint256", "bytes32", "int256"]
    /// @param              arg1 ["uint256", "bytes32", "int256"]
    function Unresolved_e38335e5(uint256 arg0, uint256 arg1) public pure {
        require(!arg0 > 0xffffffffffffffff);
        require(!(arg0) > 0xffffffffffffffff);
        require(!arg1 > 0xffffffffffffffff);
    }
}