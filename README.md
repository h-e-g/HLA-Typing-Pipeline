<div align="center">

# 🧬 HLA Typing Pipeline

**HLA genotyping pipeline for human genome sequencing data — designed for the Institut Pasteur computing cluster.**

![Status](https://img.shields.io/badge/status-OptiType%20operational%20·%20others%20WIP-yellow)
![Platform](https://img.shields.io/badge/scheduler-SLURM-blue)
![Reference genome](https://img.shields.io/badge/reference%20genome-GRCh37%20%7C%20GRCh38-informational)

</div>

---

## 📌 Overview

| | |
|---|---|
| 📥 **Inputs** | **BAM** (aligned) or **FASTQ** (reads) — genomic **DNA** or **RNA** |
| 🧭 **Reference genome** | **GRCh37** or **GRCh38** |
| 🔀 **Read type** | **Paired-end** or **single-end** |
| 🔬 **Methods planned** | `arcasHLA`, `HLA-LA`, `HLA-HD`, `OptiType`, `T1K`, `xHLA` |
| ✅ **Status** | Only **OptiType** is operational — the other methods are under development (WIP) 🚧 |
| 🐙 **Repository** | <https://github.com/h-e-g/HLA-Typing_Pipeline> |

## ⚡ Quick start

```bash
git clone https://github.com/h-e-g/HLA-Typing_Pipeline.git
cd HLA-Typing_Pipeline
# 1️⃣ Fill in Settings.txt (see ⚙️ Section 3)
# 2️⃣ Adjust paths in Launching.sh if the repo is not installed at its reference location
bash Launching.sh   # 3️⃣ Run the pipeline 🎉
```

## 📑 Table of contents

1. [🎯 Purpose of the project](#purpose)
2. [🗂️ Code organization & pipeline steps](#pipeline)
3. [⚙️ The `Settings.txt` file](#settings)
4. [🚀 Prerequisites & running the pipeline](#usage)
5. [📊 Results & logs](#results)
6. [🔬 Method comparison](#comparison)
7. [📮 Contact](#contact)

---

## <a id="purpose"></a>🎯 1. Purpose of the project

The **HLA** genes (*Human Leukocyte Antigen*), located in the **MHC** region on chromosome 6, constitute the most polymorphic region of the human genome. They play a central role in antigen presentation and the immune response. HLA genotyping is essential in many contexts: immunogenetics, donor/recipient compatibility in transplantation, association studies (GWAS), immuno-oncology (neoantigens), etc.

The **HLA-Typing_Pipeline** project automates **HLA genotyping** (class I loci: *A*, *B*, *C*; class II loci: *DPA1*, *DPB1*, *DQA1*, *DQB1*, *DRB1*) from human genome sequencing data (*Homo sapiens*):

- 📥 **Accepted inputs**: **BAM** files (aligned) or **FASTQ** (reads), genomic **DNA** or **RNA** data;
- 🧭 **Reference genome**: **GRCh37** or **GRCh38**, depending on the version the BAM data are aligned to;
- 🔀 **Read type**: **paired-end** or **single-end**;
- 🔬 **Planned methods**: `arcasHLA`, `HLA-LA`, `HLA-HD`, `OptiType`, `T1K`, `xHLA`;
- ✅ **Status**: only **OptiType** is functional to date; the other methods are being integrated (WIP).

The pipeline is designed to run on the **Institut Pasteur computing cluster** (SLURM scheduler).

---

## <a id="pipeline"></a>🗂️ 2. Code organization & pipeline steps

### 📁 2.1 Directory structure

```text
HLA-Typing_Pipeline/
├── Launching.sh                     # Pipeline entry point
├── Settings.txt                     # Configuration file (template to fill in)
└── Scripts/
    ├── HLA_Pipeline_Workflow.sh     # Main workflow — orchestrates all steps
    ├── 1___MAJ_Ressources/          # Resource-update scripts (resources required by the genotyping methods)
    ├── 2___BAM_to_FASTQ/            # BAM → FASTQ conversion scripts
    └── 3___HLA_Typing/              # HLA typing script
```

> ℹ️ **Note:** directory and file names are kept exactly as they appear in the code (including the French `MAJ_Ressources` = *resource update*).

### 🚪 2.2 Entry point: `Launching.sh`

```bash
#--- Define path to the Settings file (= configuration file)
ConfigurationFile=/pasteur/helix/projects/IGSR/HLA_Typing_Pipeline/Settings.txt

#--- Run HLA bioinformatic processing
/pasteur/helix/projects/IGSR/HLA_Typing_Pipeline/Scripts/HLA_Pipeline_Workflow.sh ${ConfigurationFile}
```

> ❗ **Important:** the path to the configuration file is **hard-coded** in `Launching.sh`. If the repository is cloned to another location, adjust this path (as well as the workflow script path).

`HLA_Pipeline_Workflow.sh` reads the configuration file, checks parameter consistency, then runs (or submits to the scheduler) the enabled steps.

### 🔄 2.3 Pipeline steps

```text
[1] Resource update : Optional
[2] Bam to Fastq Conversion : Optional (Require bam file entry)
[3 HLA Typing]
```

Each step has a `TRUE`/`FALSE` switch in `Settings.txt` and can therefore be launched **independently** of the others.

#### ▶️ Step 1 — Resource update: `Ressource_Update` 🚧 *(WIP)*

Update of the resources required by the genotyping methods: HLA reference sequence database (IPD-IMGT/HLA), references, indexes, etc. 

> 🚧 Status: under development (WIP).

#### ▶️ Step 2 — BAM → FASTQ conversion: `BAM_to_FASTQ`

If the input data are BAM files (`Input_Type=BAM`), they are converted to FASTQ (samtools / Picard), taking the read type (`Paired_End`) into account and keeping only the reads mapped to the HLA loci and the unmapped reads. This step is **skipped** if `Input_Type=FASTQ`. The generated FASTQ files serve as input for the genotyping methods that work on reads.

#### ▶️ Step 3 — HLA genotyping: `HLA_typing`

Runs the selected method (`Method`, currently `Optitype`) with method-specific parameters (mapping and ILP threads, weight of unpaired reads, etc.). Some methods don't require updates of ressources and / or Bam to Fastq conversion. 

### 🧪 2.4 Example configurations

| Goal | `Ressource_Update` | `BAM_to_FASTQ` | `HLA_typing` |
|---|:---:|:---:|:---:|
| 🔁 Full pipeline (first run) | `TRUE` | `TRUE` | `TRUE` |
| 🔄 Resource update only | `TRUE` | `FALSE` | `FALSE` |
| 📦 BAM → FASTQ conversion only | `FALSE` | `TRUE` | `FALSE` |
| 🧬 Genotyping of already available FASTQ | `FALSE` | `FALSE` | `TRUE` |

---

## <a id="settings"></a>⚙️ 3. The `Settings.txt` file

The whole pipeline is driven by a **single configuration file**: `Settings.txt`. The repository provides a **blank (template) version** that simply needs to be filled in.

General rules:

- 🧭 File/directory paths must be **absolute**;
- 🔘 Booleans take the value `TRUE` **or** `FALSE` (replace the `TRUE/FALSE` placeholder in the template with a single value);
- 🔢 Placeholders such as `int(1:8)` or `float(0:1)` indicate the **expected type and range**: replace them with a concrete numeric value;
- 🧩 Module names must exist on the cluster (check with `module avail`).

### 📋 3.1 Variable descriptions

#### 🏁 Steps to run

| Variable | Type / possible values | Description |
|---|---|---|
| `Ressource_Update` | Boolean (`TRUE` / `FALSE`) | Enables the resource-update step (HLA databases, references). *WIP* |
| `BAM_to_FASTQ` | Boolean (`TRUE` / `FALSE`) | Enables the BAM → FASTQ conversion |
| `HLA_typing` | Boolean (`TRUE` / `FALSE`) | Enables HLA genotyping |

#### 🗂️ Data configuration

| Variable | Type / possible values | Description |
|---|---|---|
| `Reference_Genome_Version` | `37` or `38` | Reference genome version (GRCh37 / GRCh38) |
| `Method` | Method name (current value: `Optitype`) | Genotyping method to use. Planned: arcasHLA, HLA-LA, HLA-HD, T1K, xHLA |
| `Paired_End` | Boolean (`TRUE` / `FALSE`) | `TRUE`: paired-end data — `FALSE`: single-end |
| `Input_Type` | `FASTQ` or `BAM` | Nature of the input data |

#### 🔧 OptiType parameters

| Variable | Type / possible values | Description |
|---|---|---|
| `threads_mapping` | Integer (1 to 8) | Number of threads allocated to the mapping step |
| `threads_ilp` | Integer (1 to 8) | Number of threads allocated to solving the integer linear program (ILP) |
| `unpaired_weight` | Float (0 to 1) | Weight given to unpaired reads in the scoring |

#### 📂 Raw data

| Variable | Type / possible values | Description |
|---|---|---|
| `Info_File` | Absolute path (file) | Metadata file in TSV format describing the samples. For each sample it must contain at least the columns SampleID, FileName1 and FileName2 (for paired-end FASTQ) |
| `Data_Dir` | Absolute path (directory) | Directory containing the raw data (BAM or FASTQ) |

#### 📤 Outputs

| Variable | Type / possible values | Description |
|---|---|---|
| `User` | String | User identifier (used to identify the analysis owner: directories, jobs, logs) |
| `TMP` | Absolute path (directory) | Temporary storage directory |
| `Out_Dir` | Absolute path (directory) | Output directory for results |

#### 🧰 Resources

| Variable | Type / possible values | Description |
|---|---|---|
| `Python_Module` | Module name (e.g. `Python/2.7.17`) | Python module (OptiType runs under Python 2) |
| `Apptainer_Module` | Module name (e.g. `apptainer/1.5.5`) | Apptainer module for running containers |
| `Samtools_Module` | Module name (e.g. `samtools/1.10`) | samtools module |
| `R_module` | Module name (e.g. `R/4.4.0`) | R module (post-processing, summary tables) |
| `R_Libraries` | Absolute path (directory) | R libraries directory |
| `Optitype` | Container URI (e.g. `docker://fred2/optitype`) | Container image used for OptiType |
| `Java_Tool` | Absolute path (binary) | Path to the Java executable (required by Picard) |
| `Picard` | Absolute path (`.jar` file) | Path to `picard.jar` (BAM manipulation) |

> ⚠️ **Note:** the `Data` section of the template is currently empty; it can host paths to reference resources (e.g. HLA sequences) as required by the methods.

### 💡 3.2 Example of a filled-in `Settings.txt`

```bash
#--- Steps to run
Ressource_Update=FALSE
BAM_to_FASTQ=TRUE
HLA_typing=TRUE

#--- Data configuration
Reference_Genome_Version=38
Method=Optitype
Paired_End=TRUE
Input_Type=BAM

#--- OptiType parameters
threads_mapping=4
threads_ilp=4
unpaired_weight=0.5

#--- Raw data
Info_File=/path/to/metadata/samples.tsv
Data_Dir=/path/to/raw/data

#--- Outputs
User=jdoe
TMP=/path/to/tmp
Out_Dir=/path/to/results

#--- Modules
Python_Module=Python/2.7.17
Apptainer_Module=apptainer/1.5.5
Samtools_Module=samtools/1.10
R_module=R/4.4.0

#--- Libraries, containers and tools
R_Libraries=/path/to/R/libs
Optitype=docker://fred2/optitype
Java_Tool=/path/to/java/jre1.8.0_73/bin/java
Picard=/path/to/picard/picard_2.25.2/picard.jar
```

---

## <a id="usage"></a>🚀 4. Prerequisites & running the pipeline

### 📦 4.1 Prerequisites

- 🔐 Access to the **Institut Pasteur computing cluster** (SLURM);
- 🧩 Available modules: `Python/2.7.17`, `apptainer/1.5.5`, `samtools/1.10`, `R/4.4.0` (or equivalents — adjust `Settings.txt` accordingly);
- 📦 **Apptainer** able to pull `docker://fred2/optitype` (network access, or pre-downloaded image converted to `.sif`);
- ☕ **Picard** (2.25.2) and **Java JRE 1.8** accessible;
- 💾 Sufficient disk space: `TMP` (the FASTQ files generated from BAMs are large) and `Out_Dir`;
- 🌱 Git.

### ⬇️ 4.2 Installation

```bash
git clone https://github.com/h-e-g/HLA-Typing_Pipeline.git
cd HLA-Typing_Pipeline
```

### ✍️ 4.3 Configuration

1. Fill in `Settings.txt` (see section 3);
2. If the repository is not installed at the reference location (`/pasteur/helix/projects/IGSR/HLA_Typing_Pipeline/`), adjust the paths in `Launching.sh`;
3. Check module availability: `module avail`.

### ▶️ 4.4 Running the pipeline

```bash
bash Launching.sh
```

- 🧾 The pipeline can also be submitted as a **SLURM job** (`sbatch`) as needed — make sure the job resources are consistent with the `threads_mapping` / `threads_ilp` parameters;
- 🎛️ To run only some steps, use the switches (see section 2.4).

### 🩺 4.5 Common issues

| Issue | Possible fix |
|---|---|
| Module not found | Check `module avail` and the exact names in `Settings.txt` |
| Container pull failure | Check network connectivity / pre-download the image (`.sif`) |
| Path not found | All paths in `Settings.txt` must be absolute |
| Job killed (memory / time) | Increase SLURM resources or reduce `threads_*` |

---

## <a id="results"></a>📊 5. Results & logs

### 🗂️ 5.1 Output organization

Results are written to `Out_Dir`, organized **by step / method** and then **by sample** (identifiers from `Info_File`). Indicative structure:

```text
Out_Dir/
├── 0_Jobs
├── 1_MAJ_Ressources
├── 2_BAM_to_FASTQ
│   ├── 0_Initialization
│   │   ├── 1_Scripts
│   │   └── 2_LogFiles
│   ├── 1_Conversion
│   │   ├── 1_Scripts
│   │   └── 2_LogFiles
│   └── 2_Validate_Conversion
│       ├── 1_Scripts
│       └── 2_LogFiles
└── 3_HLA_Typing
    ├── AllSamples
    └── <Sample_ID>
        ├── <Sample_ID>_coverage_plot.pdf
        └── <Sample_ID>_result.tsv
```

### 🔍 5.2 Which logs to consult

| Log | Content | Consult it when... |
|---|---|---|
| 🧾 Main workflow log | Startup, `Settings.txt` validation, step sequencing, blocking errors | **Always, first**: it locates the failing step |
| 📑 Per-step / per-sample logs | Details of the executed commands (conversion, mapping, ILP...) | A specific sample or step fails |
| 🖥️ SLURM logs (`.out` / `.err`) | Standard output and error of the jobs | The job stops prematurely or exceeds the allocated resources |
| 🧬 Method-internal logs | Container execution (OptiType: mapping, ILP solving) | Tool-specific error |

> 💡 **Recommended diagnostic order:** main log → log of the failing step → SLURM `.err` → method logs.

---

## <a id="comparison"></a>🔬 6. Method comparison

Accepted input formats (BAM/FASTQ), sequencing target (DNA, RNA), read types (paired/single), ability to use an up-to-date HLA database, and HLA loci covered by each method.

| Method | BAM | FASTQ | DNA | RNA | Up-to-date HLA ref | A | B | C | DPA1 | DPB1 | DQA1 | DQB1 | DRB1 |
|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| `arcasHLA` | ✅ | ✅ | ❌ | ✅ | — | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `HLA-HD` | ❌ | ✅ | ✅ | ❌ | — | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `HLA-LA` | ✅ | ❌ | ✅ | ❌ | — | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `OptiType` | ❌ | ✅ | ✅ | ❌ | ❌ | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |
| `T1K` | — | — | ✅ | ❌ | — | — | — | — | — | — | — | — | — |
| `xHLA` | ✅ | ❌ | ✅ | ❌ | — | ✅ | ✅ | ✅ | ❌ | ✅ | ❌ | ✅ | ✅ |

> 🔎 **Legend:** ✅ supported · ❌ not supported · — not documented (to be confirmed)

---

## <a id="contact"></a>📮 7. Contact

- 🐙 **GitHub repository**: <https://github.com/h-e-g/HLA-Typing_Pipeline>
- 🐛 **Bugs / suggestions**: open an *issue* on the repository
- 👩‍🔬 **Development**: Anne Beigeaud — Institut Pasteur (PFDM, GEH)

---

*README of the HLA-Typing_Pipeline project — items still under development (resource updates, integration of new methods) will be detailed in upcoming versions.*