---
title: PasswordStore Audit Report
author: D-fied
date: June 30, 2026
header-includes:
  - \usepackage{titling}
  - \usepackage{graphicx}
  - \usepackage{multirow}
  - \definecolor{MidnightBlue}{HTML}{191970}
  - \lstdefinelanguage{solidity}{keywords=[1]{contract,function,modifier,returns,return,pure,view,public,external,internal,private,payable,memory,calldata,storage,mapping,struct,enum,event,emit,indexed,constructor,fallback,receive,virtual,override,abstract,immutable,constant,using,import,library,interface,is,new,delete,if,else,while,for,do,break,continue,require,assert,revert,unchecked,try,catch,this,super,assembly},keywords=[2]{address,uint,uint8,uint16,uint32,uint64,uint128,uint256,int,int8,int256,bytes,bytes1,bytes32,bool,string},keywords=[3]{msg,block,tx,abi,type},keywords=[4]{true,false},keywordstyle=[1]\color{violet}\bfseries,keywordstyle=[2]\color{brown}\bfseries,keywordstyle=[3]\color{blue},keywordstyle=[4]\color{red},sensitive=true,comment=[l]{//},morecomment=[s]{/*}{*/},commentstyle=\color{gray}\itshape,stringstyle=\color{red},morestring=[b]",morestring=[b]'}
  - \lstdefinelanguage{mydiff}{morecomment=[f][\color{green!50!black}]+,morecomment=[f][\color{red}]-,morecomment=[f][\color{blue!60!black}]{@@},morecomment=[l]{//},commentstyle=\color{gray}\itshape}
  - \lstdefinelanguage{text}{}
  - \lstalias{diff}{mydiff}
  - \AtBeginDocument{\lstset{language=text}}
  - \setcounter{tocdepth}{4}
table-use-row-colors: true
listings-disable-line-numbers: true
listings-no-page-break: true
code-block-font-size: \small
---

\begin{titlepage}
    \centering
    \begin{figure}[h]
        \centering
        \includegraphics[width=0.5\textwidth]{logo.pdf}
    \end{figure}
    \vspace*{2cm}
    {\Huge\bfseries PasswordStore Audit Report\par}
    \vspace{1cm}
    {\Large Version 1.0\par}
    \vspace{2cm}
    {\Large\itshape D-fied\par}
    \vfill
    {\large \today\par}
\end{titlepage}

\newpage

\tableofcontents

\newpage

\maketitle

<!-- Your report starts here! -->

Prepared by: [D-fied](https://github.com/derrek-b/audit_reports)
Lead Security Researcher:
Derrek Brack

<!-- # Table of Contents
- [Table of Contents](#table-of-contents)
- [Protocol Summary](#protocol-summary)
- [Disclaimer](#disclaimer)
- [Risk Classification](#risk-classification)
- [Audit Details](#audit-details)
  - [Scope](#scope)
  - [Roles](#roles)
- [Executive Summary](#executive-summary)
  - [Issues found](#issues-found)
- [Findings](#findings)
  - [High](#high)
    - [\[H-1\] On-chain Storage Of `PasswordStore::s_password` Isn't Private, Anyone Can View](#h-1-on-chain-storage-of-passwordstores_password-isnt-private-anyone-can-view)
    - [\[H-2\] No Access Control For The `PasswordStore::setPassword(string)` Function, Anyone Can Modify](#h-2-no-access-control-for-the-passwordstoresetpasswordstring-function-anyone-can-modify)
  - [Gas](#gas)
    - [\[G-1\] `PasswordStore::s_owner` Not Declared Immutable Costs More Gas](#g-1-passwordstores_owner-not-declared-immutable-costs-more-gas)
  - [Informational](#informational)
    - [\[I-1\] `PasswordStore::getPassword()` Documentation Doesn't Match Function Definition](#i-1-passwordstoregetpassword-documentation-doesnt-match-function-definition)
- [Appendix A: G-1 Reproducer Code {#appendix-a}](#appendix-a-g-1-reproducer-code-appendix-a)
  - [A.1 Test Contract — `src/TestContract.sol` {#appendix-a-1}](#a1-test-contract--srctestcontractsol-appendix-a-1)
  - [A.2 Deploy Script — `script/DeployTestContract.s.sol` {#appendix-a-2}](#a2-deploy-script--scriptdeploytestcontractssol-appendix-a-2)
  - [A.3 Test File — `test/TestContract.t.sol` {#appendix-a-3}](#a3-test-file--testtestcontracttsol-appendix-a-3) -->

# Protocol Summary

PasswordStore is a smart-contract protocol for storing and retrieving a user's password. It is designed for a single user and only the contract's owner should have read and write access.

# Disclaimer

The D-fied team makes all effort to find as many vulnerabilities in the code in the given time period, but holds no responsibilities for the findings provided in this document. A security audit by the team is not an endorsement of the underlying business or product. The audit was time-boxed and the review of the code was solely on the security aspects of the Solidity implementation of the contracts.

\newpage

# Risk Classification

\begin{center}
\renewcommand{\arraystretch}{1.1}
\begin{tabular}{|c|c|c|c|c|}
\hline
\multicolumn{2}{|c|}{\cellcolor{gray!20}\multirow{2}{*}{}} & \multicolumn{3}{c|}{\textbf{\color{MidnightBlue}Impact}} \\
\cline{3-5}
\multicolumn{2}{|c|}{\cellcolor{gray!20}} & \color{teal}High & \color{teal}Medium & \color{teal}Low \\
\hline
\multirow{3}{*}{\raisebox{-15pt}{\rotatebox{90}{\textbf{\color{MidnightBlue}Likelihood}}}} & \color{teal}High & H & H/M & M \\
\cline{2-5}
 & \color{teal}Medium & H/M & M & M/L \\
\cline{2-5}
 & \color{teal}Low & M & M/L & L \\
\hline
\end{tabular}
\end{center}

We use the **[CodeHawks](https://docs.codehawks.com/hawks-auditors/how-to-evaluate-a-finding-severity)** severity matrix to determine severity. See the documentation for more details.

# Audit Details
**Repo**

[https://github.com/Cyfrin/3-passwordstore-audit/tree/onboarded](https://github.com/Cyfrin/3-passwordstore-audit/tree/onboarded)

**Commit Hash**

2e8f81e263b3a9d18fab4fb5c46805ffc10a9990

## Scope
```
~/src/
#-- PasswordStore.sol
```

## Roles
- Owner: user who can set and retrieve the password.
- Outsiders: everyone else should not have read or write access.

# Executive Summary
D-fied conducted a security audit of the PasswordStore protocol — a single-contract Solidity system intended to allow a designated owner to store and retrieve a password on-chain. The audit was performed over one day by Derrek Brack (Lead Security Researcher), covering `src/PasswordStore.sol` at commit `2e8f81e263b3a9d18fab4fb5c46805ffc10a9990`.

The review identified **4 findings: 2 High, 1 Gas optimization, and 1 Informational**. Both High-severity issues stem from fundamental design assumptions that are incompatible with the transparent nature of public blockchains. Storage variables marked `private` remain publicly readable on-chain, defeating the protocol's core promise of confidential password storage (H-1). Additionally, the `setPassword` function lacks access control, allowing any address to overwrite the stored password without authorization (H-2).

**Recommendation:** Given that PasswordStore's core objective — private on-chain password storage — is architecturally incompatible with public blockchains, D-fied does not recommend deploying this protocol as-is. The vulnerability described in H-1 cannot be fully mitigated by patching; only architectural changes (off-chain storage of encrypted secrets, or migration to a chain with native private state) can meaningfully address it. H-2 and the remaining findings should be corrected in any subsequent refactor or successor implementation.

## Issues found
\begin{center}
\rowcolors{2}{gray!10}{white}
\begin{tabular}{|c|c|}
\hline
\textbf{\color{teal}Severity} & \textbf{\color{teal}Number of findings} \\
\hline
High   & 2 \\
\hline
Medium & 0 \\
\hline
Low    & 0 \\
\hline
Gas    & 1 \\
\hline
Info   & 1 \\
\hline
\textbf{\color{red}TOTAL} & \textbf{\color{red}4} \\
\hline
\end{tabular}
\end{center}

# Findings
## High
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
```{.solidity language=solidity .numberLines startFrom="28"}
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
   cast send <ADDRESS FROM DEPLOYMENT> "setPassword(string)" "NotMyPassword" --rpc-url <ANVIL RPC URL> --private-key 0x59c6995e998f97a5a0044966f0945389dc9e86dae88c7a8412f4603b6b78690d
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

```{.diff language=diff .numberLines startFrom="28"}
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


## Gas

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
```{.diff language=diff .numberLines startFrom="14"}
-   address private s_owner;
+   address private immutable s_owner;
    string private s_password;
```

## Informational

### [I-1] `PasswordStore::getPassword()` Documentation Doesn't Match Function Definition

**Description:** The natspec comments for `PasswordStore::getPassword()` include a parameter called newPassword, but the function definition has no parameters.

```{.solidity language=solidity .numberLines startFrom="33"}
    /*
    * @notice This allows only the owner to retrieve the password.
>>  * @param newPassword The new password to set. @audit-issue there is no parameter for this function
    */
    function getPassword() external view returns (string memory) {
```

**Impact:** Natspec is incorrect.

**Proof of Concept:** N/A

**Recommended Mitigation:** Remove newPassword @param entry from natspec.

```{.diff language=diff .numberLines startFrom="33"}
    /*
    * @notice This allows only the owner to retrieve the password.
-   * @param newPassword The new password to set.
    */
    function getPassword() external view returns (string memory) {
```

\newpage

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
// SPDX-License-Identifier: MIT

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
