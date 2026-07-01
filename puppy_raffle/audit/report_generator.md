---
title: Puppy Raffle Security Review
author: D-fied
date: July 1, 2026 - @todo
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
    {\Huge\bfseries Puppy Raffle Security Review\par}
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

# Protocol Summary

@todo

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
\begin{center}
\rowcolors{2}{gray!10}{white}
\begin{tabular}{|c|c|}
\hline
\textbf{\color{teal}Severity} & \textbf{\color{teal}Number of findings} \\
\hline
High   & @todo \\
\hline
Medium & @todo \\
\hline
Low    & @todo \\
\hline
Gas    & @todo \\
\hline
Info   & @todo \\
\hline
\textbf{\color{red}TOTAL} & \textbf{\color{red} @todo } \\
\hline
\end{tabular}
\end{center}

# Findings
## High @todo
## Medium @todo
## Low @todo
## Gas @todo
## Informational @todo
# Appendix
