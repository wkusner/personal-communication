%% pcreport.cls -- reports and notes in "personal communication"
%% (https://github.com/wkusner/personal-communication, doi:10.5281/zenodo.24173109).
%%
%% A letter-style layout on top of amsart, in the spirit of the American Mathematical Monthly
%% (Times, a quiet page), Experimental Mathematics (statements first, status on every claim)
%% and Physical Review Letters (a compact abstract that stands on its own):
%%   * page 1 is a cover sheet: the report's identifiers in the upper right corner, a modest
%%     title, the abstract, and the facts a reader needs to cite it;
%%   * later pages carry only a small running line with the identifier and short title;
%%   * the author's name and affiliation close the report, as at the end of a letter.
%% Documents written for amsart compile unchanged after \documentclass{pcreport}; the
%% \report... commands below add the report's identifiers.
%%
%% Commands
%%   \reportid{TR-2026-3}   \reportkind{Technical report}   \reportarea{...}
%%   \reportdate{30 November 2026}   \reportdoi{10.5281/zenodo.24173109}
%%   \reportseal{S-2026-9}{<64 hex digits or "to be sealed">}   (optional: a sealed full version)
%%   \reportstatus{...}      (optional: one line on refereeing and corrections)
%%   \reportsealtext{...}    (optional: the Sealed line in full, for a report citing several seals)
%%   \sealed  or \sealed[S-2026-9]   prints [sealed] or [sealed S-2026-9] in a typewriter face:
%%            marks a statement whose argument is not published, only sealed by its hash.
%%   \level{3}   prints the verification level in small capitals (0 numerical, 1 high precision,
%%            2 interval, 3 exact, 4 accepted by a named independent checker).
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{pcreport}[2026/11/30 v1.0 personal communication: letter-style reports]
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{amsart}}
\ProcessOptions\relax
\LoadClass[11pt,oneside]{amsart}

%% ---------------------------------------------------------------- fonts and page
\RequirePackage[T1]{fontenc}
\IfFileExists{newtxtext.sty}{%
  \RequirePackage{newtxtext}\RequirePackage[varvw]{newtxmath}}{%
  \RequirePackage{txfonts}}
\RequirePackage[letterpaper,margin=1.15in,top=1.05in,bottom=1.1in,headsep=0.3in]{geometry}
\RequirePackage[protrusion=true,expansion=false]{microtype}
\RequirePackage{xcolor}
\linespread{1.04}
\setlength{\parindent}{1.2em}
\definecolor{pcgray}{gray}{0.38}

%% ---------------------------------------------------------------- metadata
\def\pc@id{}\def\pc@kind{Technical report}\def\pc@area{}
\def\pc@date{\today}\def\pc@doi{10.5281/zenodo.24173109}
\def\pc@sealid{}\def\pc@sealhash{}\def\pc@sealtext{}\def\pc@status{}
\newcommand\reportid[1]{\gdef\pc@id{#1}}
\newcommand\reportkind[1]{\gdef\pc@kind{#1}}
\newcommand\reportarea[1]{\gdef\pc@area{#1}}
\newcommand\reportdate[1]{\gdef\pc@date{#1}}
\newcommand\reportdoi[1]{\gdef\pc@doi{#1}}
\newcommand\reportseal[2]{\gdef\pc@sealid{#1}\gdef\pc@sealhash{#2}}
\newcommand\reportstatus[1]{\gdef\pc@status{#1}}
\newcommand\reportsealtext[1]{\gdef\pc@sealtext{#1}}
\newcommand\signaturename{W\"oden Kusner}
\newcommand\signatureaffil{Lawrence University, Appleton, Wisconsin}

\newcommand\sealed[1][]{\texttt{[sealed\if\relax\detokenize{#1}\relax\else\ #1\fi]}}
\newcommand\level[1]{\textup{\textsc{level~#1}}}

%% ---------------------------------------------------------------- headings
\def\section{\@startsection{section}{1}\z@{1.5\linespacing\@plus.5\linespacing}%
  {.55\linespacing}{\normalfont\bfseries\large\raggedright}}
\def\subsection{\@startsection{subsection}{2}\z@{1.0\linespacing\@plus.4\linespacing}%
  {-.6em}{\normalfont\bfseries}}
\def\subsubsection{\@startsection{subsubsection}{3}\z@{.6\linespacing\@plus.3\linespacing}%
  {-.5em}{\normalfont\itshape}}
\renewcommand\thesection{\arabic{section}}
\def\@seccntformat#1{\csname the#1\endcsname.\enspace}

%% ---------------------------------------------------------------- running line
\def\ps@pcreport{\ps@empty
  \def\@oddhead{\hfil{\footnotesize\color{pcgray}\textit{personal communication}%
    \ifx\pc@id\@empty\else\enspace\textperiodcentered\enspace\pc@id\fi
    \enspace\textperiodcentered\enspace\textsc{\shorttitle}}}%
  \let\@evenhead\@oddhead
  \def\@oddfoot{\hfil{\footnotesize\thepage}\hfil}\let\@evenfoot\@oddfoot}
\def\ps@pccover{\ps@empty\def\@oddfoot{\hfil{\footnotesize\thepage}\hfil}\let\@evenfoot\@oddfoot}

%% ---------------------------------------------------------------- abstract and cover sheet
\newbox\pc@abstractbox
\renewenvironment{abstract}{%
  \global\setbox\pc@abstractbox\vbox\bgroup\hsize\textwidth\normalfont\normalsize
  \setlength{\parindent}{1.2em}\noindent\ignorespaces}{\par\egroup}

\renewcommand\maketitle{\par
  \thispagestyle{pccover}%
  \begingroup\parindent\z@
  % the identifiers, upper right
  \hfill\begin{minipage}[t]{0.5\textwidth}\raggedleft\footnotesize
    \textit{personal communication}\\
    \ifx\pc@id\@empty\else\pc@kind\ \pc@id\\\fi
    \ifx\pc@area\@empty\else\pc@area\\\fi
    \pc@date\\
    concept \href{https://doi.org/\pc@doi}{doi:\pc@doi}%
  \end{minipage}\par
  \vspace{2.2\baselineskip}%
  % a modest title
  {\raggedright\normalsize\bfseries\@title\par}%
  \vspace{0.35\baselineskip}%
  {\color{pcgray}\rule{0.32\textwidth}{0.4pt}}\par
  \vspace{1.1\baselineskip}%
  % the abstract, as a cover sheet
  \ifvoid\pc@abstractbox\else
    {\small\scshape Abstract}\par\vspace{0.3\baselineskip}%
    \unvbox\pc@abstractbox\par
  \fi
  \vspace{1.4\baselineskip}%
  % what a reader needs to cite it
  {\small
  \def\pc@item##1##2{\noindent\raggedright\hangindent=1.2em\hangafter=1\textsc{##1}\enspace##2\par\vspace{0.25\baselineskip}}%
  \pc@item{Cite as}{\signaturename, \emph{\@title}, \MakeLowercase{\pc@kind}%
    \ifx\pc@id\@empty\else\ \pc@id\fi\ in \emph{personal communication}, Zenodo (\pc@year),
    \href{https://doi.org/\pc@doi}{doi:\pc@doi}.}%
  \ifx\pc@sealtext\@empty\else\pc@item{Sealed}{\pc@sealtext}\fi
  \ifx\pc@sealid\@empty\else
    \pc@item{Sealed}{The full version is sealed as \pc@sealid{} in the ledger of \emph{personal communication}
      \ifx\pc@sealhash\@empty(SHA-256 to follow)\else(SHA-256 {\footnotesize\ttfamily\pc@sealhash})\fi,
      dated by an OpenTimestamps proof. Statements marked \sealed{} have their full arguments there.}\fi
  \ifx\@subjclass\@empty\else\pc@item{MSC 2020}{\@subjclass}\fi
  \ifx\@keywords\@empty\else\pc@item{Keywords}{\@keywords}\fi
  \ifx\pc@status\@empty
    \pc@item{Status}{Unrefereed. Corrections are issued as new reports, not by editing this one.}%
  \else\pc@item{Status}{\pc@status}\fi
  }%
  \endgroup
  \clearpage
  \pagestyle{pcreport}%
  \global\let\maketitle\relax}
% the year in "Cite as"; \reportyear overrides
\def\pc@year{\the\year}
\newcommand\reportyear[1]{\gdef\pc@year{#1}}
\AtBeginDocument{\providecommand\href[2]{#2}}

%% amsart keeps \subjclass and \keywords for its own title page; keep plain copies for ours
\def\@subjclass{}\def\@keywords{}
\renewcommand\subjclass[2][2020]{\gdef\@subjclass{#2}}
\renewcommand\keywords[1]{\gdef\@keywords{#1}}

%% ---------------------------------------------------------------- the signature
\AtEndDocument{\par\vspace{1.2\baselineskip}%
  \noindent\hfill\begin{minipage}[t]{0.6\textwidth}\raggedleft\normalsize\signaturename\\
   {\small\signatureaffil}\end{minipage}\par}

%% ---------------------------------------------------------------- bibliography
\renewcommand\bibliofont{\footnotesize}
\endinput
