---
title: Puppy Raffle Security Review
author: D-fied
date: July 1, 2026 - @todo
header-includes:
  - \usepackage{titling}
  - \usepackage{graphicx}
---

\begin{titlepage}
    \centering
    \begin{figure}[h]
        \centering
        \includegraphics[width=0.5\textwidth]{logo.pdf}
    \end{figure}
    \vspace*{2cm}
    {\Huge\bfseries Puppy Raffle Security Review\par}
    \vspace{1cm}
    {\Large Version 1.0\par}
    \vspace{2cm}
    {\Large\itshape D-fied\par}
    \vfill
    {\large \today\par}
\end{titlepage}

\maketitle

<!-- Your report starts here! -->

Prepared by: [D-fied](https://github.com/derrek-b/audit_reports)
Lead Auditors:
Derrek Brack

# Table of Contents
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
  - [High @todo](#high-todo)
  - [Medium @todo](#medium-todo)
  - [Low @todo](#low-todo)
  - [Gas @todo](#gas-todo)
  - [Informational @todo](#informational-todo)
- [Appendix](#appendix)

# Protocol Summary

Protocol does X, Y, Z - @todo

# Disclaimer

The YOUR_NAME_HERE team makes all effort to find as many vulnerabilities in the code in the given time period, but holds no responsibilities for the findings provided in this document. A security audit by the team is not an endorsement of the underlying business or product. The audit was time-boxed and the review of the code was solely on the security aspects of the Solidity implementation of the contracts.

# Risk Classification

|            |        | Impact |        |     |
| ---------- | ------ | ------ | ------ | --- |
|            |        | High   | Medium | Low |
|            | High   | H      | H/M    | M   |
| Likelihood | Medium | H/M    | M      | M/L |
|            | Low    | M      | M/L    | L   |

We use the [CodeHawks](https://docs.codehawks.com/hawks-auditors/how-to-evaluate-a-finding-severity) severity matrix to determine severity. See the documentation for more details.

# Audit Details
**Repo**

[https://github.com/Cyfrin/4-puppy-raffle-audit](https://github.com/Cyfrin/4-puppy-raffle-audit)

**Commit Hash**

2a47715b30cf11ca82db148704e67652ad679cd8

## Scope
```
./src/
#-- PuppyRaffle.sol
```

## Roles
- Owner: Deployer of the protocol, has the power to change the wallet address to which fees are sent through the changeFeeAddress function.
- Player: Participant of the raffle, has the power to enter the raffle with the enterRaffle function and refund value through refund function.

# Executive Summary
@todo

## Issues found

| Severity | Number of findings |
| -------- | :----------------: |
| High     | @todo              |
| Medium   | @todo              |
| Low      | @todo              |
| Gas      | @todo              |
| Info     | @todo              |
| TOTAL    | @todo              |

# Findings
## High @todo
## Medium @todo
## Low @todo
## Gas @todo
## Informational @todo
# Appendix
