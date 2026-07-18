# NHP vs Human Behavioural Pipeline

Reproduces all NHP vs human learning curve figures and statistical comparisons
from raw `ResultsAll` data.

## Prerequisites

- MATLAB R2021a or later
- Statistics and Machine Learning Toolbox (`ranksum`, `boxplot`, `swarmchart`)

## Data Required

| File/Folder | Description |
|---|---|
| `ResultsAll/` | Raw behavioural `.mat` files, organised as `ResultsAll/Buzz/` and `ResultsAll/Theo/` |
| `input_human_bhv_data.mat` | Human learning trial data (must contain `LearningTrials_ms.learningTrial`) |

## Setup

1. Open `run_nhpVsHuman_pipeline.m` in MATLAB.
2. Edit the three variables at the top:

```matlab
resultsAllDir = '/path/to/ResultsAll';
humanDataFile = '/path/to/input_human_bhv_data.mat';
figuresDir    = '/path/to/output/figures';
```

3. Run: press **F5** or type `run('run_nhpVsHuman_pipeline.m')` in the Command Window.

## What It Does

```
ResultsAll/*.mat  +  humanDataFile
        │
        ▼
  build_bhvData()
        │ Inclusion criteria applied here:
        │   1. nTrials >= 30
        │   2. blockCode in {2, 3}  ← Novel 1 and Novel 2 blocks ONLY
        │   3. No colour reversal (except Novel 1)
        │ → bhvData_allSess.mat
        ▼
  compute_lc_results()     ← Smith EM on included rows only
        │ → learningCurveResults_allSess.mat
        ├──────────────────────────────────────┐
        ▼                                      ▼
  plot_lc_heatmap('all')          compare_nhp_vs_human('all')
  plot_lc_heatmap('lt40')         compare_nhp_vs_human('lt40')
                                  → rankSumStats_allsessions.mat
                                  → rankSumStats_sessionsLessThan40.mat
        │
        ▼
  save_open_figures()  →  figuresDir/  (.pdf + .png)
```

## Outputs

| File | Description |
|---|---|
| `ResultsAll/bhvData_allSess.mat` | Behavioural data table, one row per source file |
| `ResultsAll/learningCurveResults_allSess.mat` | Smith EM learning curves |
| `ResultsAll/rankSumStats_allsessions.mat` | Stats: all learned sessions |
| `ResultsAll/rankSumStats_sessionsLessThan40.mat` | Stats: sessions with learning trial ≤ 40 |
| `figuresDir/Block_2_heatmap_all.pdf/.png` | Heatmap, all sessions |
| `figuresDir/Block_2_heatmap_lt40.pdf/.png` | Heatmap, sessions ≤ 40 |
| `figuresDir/Learning_trial_monkey_vs_human_allsessions.pdf/.png` | Boxplot, all sessions |
| `figuresDir/Learning_trial_monkey_vs_human_sessionsLessThan40.pdf/.png` | Boxplot, ≤ 40 |

## Inclusion Criteria

Files are included in the analysis only if all three criteria are met:
1. **≥ 30 valid trials** (Correct or Incorrect outcomes only)
2. **Novel block** — blockCode 2 (Novel 1) or 3 (Novel 2). Fixed Start (block 1) and
   Fixed End (block 4) are excluded.
3. **No colour reversal** — sessions where Wood/Steel context colours changed
   mid-session are excluded, except for Novel 1 blocks (blockCode 2).

The `include` column in `bhvData_allSess.mat` records which rows passed.

## Notes

- `alvr_dir.m` in `helpers/` contains hardcoded paths for the original developer's
  machine and is not called during a normal pipeline run. It is bundled for reference only.
- All Smith EM dependencies (`forwardfilter`, `backwardfilter`, `em_bino`, `pdistnv2`,
  `newtonsolve`) and `hex2rgb` are bundled in `helpers/` — no additional downloads needed.
