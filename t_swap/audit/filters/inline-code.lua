-- inline-code.lua
-- Rewrites pandoc's inline code (single backticks in markdown) as
-- \colorbox{gray!15}{\texttt{...}} for a visible highlighted appearance.
--
-- Fixes two issues with pandoc's default --listings inline handling:
--   1. \lstinline produces text with no visible background (looks weak).
--   2. \lstinline fails in section headers (verbatim can't be re-processed
--      through TOC / PDF bookmark expansions), often falling back to unstyled
--      \texttt{}. This filter uses non-verbatim \texttt{}, which works fine
--      in headers and everywhere else.
--
-- LaTeX special characters and backtick are escaped so any inline code
-- containing them (comment markers, math, macros, etc.) renders correctly.

local replacements = {
  ["\\"] = "\\textbackslash{}",
  ["{"]  = "\\{",
  ["}"]  = "\\}",
  ["$"]  = "\\$",
  ["&"]  = "\\&",
  ["#"]  = "\\#",
  ["^"]  = "\\^{}",
  ["_"]  = "\\_",
  ["%"]  = "\\%",
  ["~"]  = "\\~{}",
  ["`"]  = "\\textasciigrave{}",
}

function Code(el)
  local escaped = el.text:gsub("[\\{}$&#^_%%~`]", replacements)
  return pandoc.RawInline('latex', '\\colorbox{gray!15}{\\textcolor{purple}{\\texttt{' .. escaped .. '}}}')
end
