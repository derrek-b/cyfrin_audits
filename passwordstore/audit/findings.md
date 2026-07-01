### [H-1] On-chain Storage Of `PasswordStore::s_password` Isn't Private, Anyone Can View

**Description:** Marking storage variables as private only hides them from other contracts, but they are still visible on-chain. There's no way to hide `PasswordStore::s_password`, defeating the purpose of the contract.

**Impact:** The password will be visible to anyone.

**Proof of Concept:** To test locally using forge:

1. start node:
   ```
   anvil
   ```
2. in a new terminal deploy PasswordStore contract:
   ```
   forge create --rpc-url <ANVIL RPC URL> --unlocked --from 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 src/PasswordStore.sol:PasswordStore --broadcast
   ```
3. set a password:
   ```
   cast send <ADDRESS FROM DEPLOYMENT> "setPassword(string)" "MyPassword" --rpc-url <ANVIL RPC URL> --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
   ```
4. get password value from storage:
   ```
   cast storage <ADDRESS FROM DEPLOYMENT> 1 --rpc-url <ANVIL RPC URL>
   ```
5. convert to string to confirm password:
   ```
   cast to-ascii <VALUE RETURNED FROM #4>
   ```

**Recommended Mitigation:** Short term, don't store a private password in the contract
Long term, consider a different mechanism for storing passwords. Maybe store the password off-chain and store an encryption of the password in the contract; but then a second password would be needed to decrypt/access the original password.

### [H-2] No Access Control For The `PasswordStore::setPassword(string)` Function, Anyone Can Modify

**Description:** There is no access control implemented in `PasswordStore::setPassword(string)` allowing anyone to set a password.
```{.solidity language=solidity}
function setPassword(string memory newPassword) external {
>>  // @audit-issue no access controls
    s_password = newPassword;
    emit SetNetPassword();
}
```

**Impact:** Anyone, not just the owner, can set a new password.

**Proof of Concept:** To test locally using forge:

1. start node:
   ```
   anvil
   ```
2. in a new terminal deploy PasswordStore contract:
   ```
   forge create --rpc-url <ANVIL RPC URL> --unlocked --from 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 src/PasswordStore.sol:PasswordStore --broadcast
   ```
3. set a password using owner's account:
   ```
   cast send <ADDRESS FROM DEPLOYMENT> "setPassword(string)" "MyPassword" --rpc-url<ANVIL RPC URL> --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
   ```
4. set a new password from non-owner account:
   ```
   cast send <ADDRESS FROM DEPLOYMENT>"setPassword(string)" "NotMyPassword" --rpc-url <ANVIL RPC URL> --private-key 0x59c6995e998f97a5a0044966f0945389dc9e86dae88c7a8412f4603b6b78690d
   ```
6. get password value from storage:
   ```
   cast storage 0x5FbDB2315678afecb367f032d93F642f64180aa3 1 --rpc-url <ANVIL RPC URL>
   ```
7. convert to string to confirm password:
   ```
   cast to-ascii <VALUE RETURNED FROM #5>
   ```

**Recommended Mitigation:** Add the same owner validation used in `PasswordStore::getPassword()` before setting the new password and emitting the event:

```{.diff language=diff}
function setPassword(string memory newPassword) external {
+   if (msg.sender != s_owner) {
+       revert PasswordStore__NotOwner();
+   }
    s_password = newPassword;
    emit SetNetPassword();
}
```

Add a test to catch reversions
```{.solidity language=solidity}
function test_non_owner_cannot_set_password(address rando) public {
    vm.assume(owner != rando);
    vm.prank(rando);
    string memory newPassword = "badPassword";
    vm.expectRevert();
    passwordStore.setPassword(newPassword);
}
```

### [G-1] `PasswordStore::s_owner` Not Declared Immutable Costs More Gas

**Description:** Immutable variables are not stored in an on-chain storage slot, they are stored in the contract bytecode, therefore, viewing them requires a PUSH operation, not an SLOAD operation, resulting in significant gas savings

**Impact:** Variables that don't change that aren't marked as immutable or constant require more gas when retrieved.

**Proof of Concept:** To test locally using forge:

1. Create the test contract (see [Appendix A.1](#appendix-a-1) for full source).
2. Create the deploy script (see [Appendix A.2](#appendix-a-2)) and test file (see [Appendix A.3](#appendix-a-3)).
3. Run test with `gas-report` flag:
   ```
   forge test --match-path test/TestContract.t.sol --gas-report
   ```


**Recommended Mitigation:** Add `immutable` scope to `PasswordStore::s_owner`
```{.diff language=diff}
-   address private s_owner;
+   address private immutable s_owner;
    string private s_password;
```

### [I-1] `PasswordStore::getPassword()` Documentation Doesn't Match Function Definition

**Description:** The natspec comments for `PasswordStore::getPassword()` include a parameter called newPassword, but the function definition has no parameters.

```{.solidity language=solidity}
    /*
    * @notice This allows only the owner to retrieve the password.
>>  * @param newPassword The new password to set. @audit-issue there is no parameter for this function
    */
    function getPassword() external view returns (string memory) {
```

**Impact:** Natspec is incorrect.

**Proof of Concept:** N/A

**Recommended Mitigation:** Remove newPassword @param entry from natspec.

```{.diff language=diff}
    /*
    * @notice This allows only the owner to retrieve the password.
-  * @param newPassword The new password to set.
    */
    function getPassword() external view returns (string memory) {
```

# Appendix A: G-1 Reproducer Code {#appendix-a}

The following code reproduces the gas-cost comparison demonstrated in [\[G-1\]](#g-1-passwordstores_owner-not-declared-immutable-costs-more-gas).

## A.1 Test Contract — `src/TestContract.sol` {#appendix-a-1}

```{.solidity language=solidity}
//SPDX-LICENSE-IDENTIFIER: MIT

pragma solidity ^0.8.0;

contract TestContract {
    address private owner;
    address private immutable alsoOwner;

    constructor() {
        owner = msg.sender;
        alsoOwner = msg.sender;
    }

    function getOwner() external view returns (address) {
        return owner;
    }

    function getAlsoOwner() external view returns (address) {
        return alsoOwner;
    }
}
```

## A.2 Deploy Script — `script/DeployTestContract.s.sol` {#appendix-a-2}

```{.solidity language=solidity}
// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import {Script, console2} from "forge-std/Script.sol";
import {TestContract} from "../src/TestContract.sol";

contract DeployTestContract is Script {
    function run() public returns (TestContract) {
        vm.startBroadcast();
        TestContract testContract = new TestContract();
        vm.stopBroadcast();
        return testContract;
    }
}
```

## A.3 Test File — `test/TestContract.t.sol` {#appendix-a-3}

```{.solidity language=solidity}
// SPDX-License-Identifier: MIT
pragma solidity 0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {TestContract} from "../src/TestContract.sol";
import {DeployTestContract} from "../script/DeployTestContract.s.sol";

contract TestContractTest is Test {
    TestContract public testContract;
    DeployTestContract public deployer;
    address public owner;

    function setUp() public {
        deployer = new DeployTestContract();
        testContract = deployer.run();
        owner = msg.sender;
    }

    function test_gas_costs_private_vs_immutable() public {
        vm.startPrank(owner);
        address _owner = testContract.getOwner();
        address _alsoOwner = testContract.getAlsoOwner();
        assertEq(_owner, _alsoOwner);
    }
}
```
