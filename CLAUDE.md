# CLAUDE.md - AI Assistant Guide for Climate Data Scripts

## Repository Overview

**Repository Name**: climate_data_scripts
**Purpose**: Scripts and tools for processing, analyzing, and visualizing climate data
**Remote**: padavatan/climate_data_scripts
**Current Status**: 🚀 **New Repository** - Currently being initialized

This document provides comprehensive guidance for AI assistants working on this codebase, including structure, conventions, and development workflows.

---

## Current Repository State

**As of 2025-12-06**, this is a **new repository** with minimal structure:

```
climate_data_scripts/
├── .git/              # Git repository
└── CLAUDE.md          # This file
```

**What exists:**
- Git repository initialized
- This guidance document (CLAUDE.md)
- Feature branch: `claude/claude-md-miubixh63t3b1paf-01DYJU6gG41wuTXC1tR2aSEy`

**What needs to be created:**
- All directories and modules described below
- Initial Python package structure
- Configuration files
- Documentation
- Test framework

**Next Steps for Initial Setup:**
1. Create basic directory structure
2. Add .gitignore file
3. Create requirements.txt
4. Set up src/ package structure
5. Add README.md
6. Create initial test structure

---

## Table of Contents

1. [Codebase Structure](#codebase-structure)
2. [Development Workflow](#development-workflow)
3. [Code Conventions](#code-conventions)
4. [Data Handling Guidelines](#data-handling-guidelines)
5. [Testing Requirements](#testing-requirements)
6. [Documentation Standards](#documentation-standards)
7. [Common Tasks](#common-tasks)
8. [AI Assistant Guidelines](#ai-assistant-guidelines)

---

## Codebase Structure

### Target Directory Layout

**Note:** This is the intended structure for this repository. See [Current Repository State](#current-repository-state) for what currently exists.

```
climate_data_scripts/
├── data/                   # Data files (should be in .gitignore)
│   ├── raw/               # Raw, unprocessed data
│   ├── processed/         # Cleaned and processed data
│   └── output/            # Generated outputs
├── scripts/               # Main analysis and processing scripts
│   ├── data_processing/   # Data cleaning and transformation
│   ├── analysis/          # Statistical analysis scripts
│   └── visualization/     # Plotting and visualization scripts
├── src/                   # Reusable Python modules
│   ├── __init__.py
│   ├── data_loader.py     # Data loading utilities
│   ├── processors.py      # Data processing functions
│   ├── analyzers.py       # Analysis functions
│   └── visualizers.py     # Visualization utilities
├── notebooks/             # Jupyter notebooks for exploration
├── tests/                 # Unit and integration tests
│   ├── test_data_loader.py
│   ├── test_processors.py
│   └── test_analyzers.py
├── configs/               # Configuration files
│   └── config.yaml        # Main configuration
├── docs/                  # Additional documentation
├── requirements.txt       # Python dependencies
├── .gitignore            # Git ignore rules
├── README.md             # Project documentation
└── CLAUDE.md             # This file
```

### Key Modules and Their Purpose

- **data_loader.py**: Functions for loading climate data from various sources (CSV, NetCDF, API endpoints)
- **processors.py**: Data cleaning, normalization, and transformation utilities
- **analyzers.py**: Statistical analysis, trend detection, anomaly detection
- **visualizers.py**: Plotting functions for time series, maps, and statistical plots

---

## Development Workflow

### Branch Strategy

- **Main branch**: `main` (or `master`) - stable, production-ready code
- **Feature branches**: `claude/claude-md-<session-id>` for AI-assisted development
- Always develop on the designated feature branch
- Never commit directly to main without review

### Git Workflow

1. **Starting Work**
   ```bash
   git checkout -b claude/<feature-branch-name>
   ```

2. **Committing Changes**
   ```bash
   git add <files>
   git commit -m "descriptive message"
   ```
   - Use clear, descriptive commit messages
   - Format: `<type>: <description>`
   - Types: feat, fix, refactor, docs, test, data, analysis

3. **Pushing Changes**
   ```bash
   git push -u origin <branch-name>
   ```
   - Branch must start with 'claude/' and end with matching session ID
   - Retry up to 4 times with exponential backoff on network errors

4. **Creating Pull Requests**
   - Include summary of changes
   - Document any data sources used
   - Include test results
   - Mention any new dependencies

---

## Code Conventions

### Python Style

- **PEP 8 Compliance**: Follow PEP 8 style guide
- **Line Length**: Maximum 100 characters
- **Imports**: Group in order (standard library, third-party, local)
- **Type Hints**: Use type hints for function signatures

### Naming Conventions

```python
# Variables and functions: snake_case
temperature_data = load_data()
def calculate_anomaly(data, baseline):
    pass

# Classes: PascalCase
class ClimateDataProcessor:
    pass

# Constants: UPPER_SNAKE_CASE
MAX_TEMPERATURE = 50.0
DEFAULT_BASELINE_PERIOD = (1981, 2010)
```

### Function Documentation

Use docstrings for all public functions:

```python
def calculate_temperature_anomaly(data: pd.DataFrame,
                                  baseline_period: tuple) -> pd.DataFrame:
    """
    Calculate temperature anomalies relative to baseline period.

    Args:
        data: DataFrame with 'date' and 'temperature' columns
        baseline_period: Tuple of (start_year, end_year) for baseline

    Returns:
        DataFrame with added 'anomaly' column

    Raises:
        ValueError: If baseline period not found in data
    """
    pass
```

---

## Data Handling Guidelines

### Data Sources

- **Document all data sources**: Include URLs, access dates, and citations
- **Version control**: Track data provenance and versions
- **Never commit large data files**: Use .gitignore for data/ directory
- **Use relative paths**: Avoid hardcoded absolute paths

### Data Processing Best Practices

1. **Validate input data**
   - Check for missing values
   - Verify data types
   - Validate date ranges
   - Check for outliers

2. **Preserve raw data**
   - Never modify raw data files
   - Save processed data separately
   - Document all transformations

3. **Handle missing data explicitly**
   ```python
   # Good: Explicit handling
   if data.isnull().any().any():
       data = data.fillna(method='interpolate')

   # Bad: Silent failures
   data = data.dropna()  # Without checking what's dropped
   ```

4. **Use appropriate data structures**
   - pandas for tabular data
   - xarray for multidimensional climate data
   - geopandas for spatial data

### Common Climate Data Formats

- **CSV**: Simple time series data
- **NetCDF**: Gridded climate model output
- **GeoJSON**: Spatial data
- **HDF5**: Large hierarchical datasets

---

## Testing Requirements

### Test Coverage

- Aim for >80% code coverage
- Write tests for all data processing functions
- Include edge cases and error conditions

### Test Structure

```python
import pytest
import pandas as pd
from src.processors import calculate_anomaly

def test_calculate_anomaly_basic():
    """Test anomaly calculation with simple dataset."""
    # Arrange
    data = pd.DataFrame({
        'date': pd.date_range('2020-01-01', periods=10),
        'temperature': [15, 16, 14, 15, 17, 16, 15, 14, 16, 15]
    })

    # Act
    result = calculate_anomaly(data, baseline=15)

    # Assert
    assert 'anomaly' in result.columns
    assert result['anomaly'].iloc[0] == 0

def test_calculate_anomaly_missing_data():
    """Test anomaly calculation with missing values."""
    # Test implementation
    pass
```

### Running Tests

```bash
# Run all tests
pytest tests/

# Run with coverage
pytest --cov=src tests/

# Run specific test file
pytest tests/test_processors.py
```

---

## Documentation Standards

### Code Documentation

- **Module-level docstrings**: Describe module purpose
- **Function docstrings**: Use Google or NumPy style
- **Inline comments**: Explain complex logic, not obvious code
- **README.md**: Project overview, setup instructions, usage examples

### Data Documentation

- **Data dictionaries**: Document all data fields
- **Metadata files**: Include units, sources, processing steps
- **Analysis notebooks**: Document methodology and assumptions

### Example Data Dictionary

```yaml
# data/processed/temperature_data.csv
fields:
  date:
    type: datetime
    format: YYYY-MM-DD
    description: Observation date

  temperature:
    type: float
    units: degrees Celsius
    description: Daily mean temperature

  anomaly:
    type: float
    units: degrees Celsius
    description: Deviation from 1981-2010 baseline
```

---

## Common Tasks

### Loading Climate Data

```python
import pandas as pd
import xarray as xr

# Load CSV time series
data = pd.read_csv('data/raw/temperature.csv', parse_dates=['date'])

# Load NetCDF gridded data
ds = xr.open_dataset('data/raw/climate_model.nc')
```

### Processing Time Series

```python
# Resample to monthly means
monthly = data.resample('M', on='date').mean()

# Calculate rolling averages
data['temp_ma'] = data['temperature'].rolling(window=30).mean()

# Detect trends
from scipy.stats import linregress
slope, intercept, r_value, p_value, std_err = linregress(
    data.index.values, data['temperature']
)
```

### Creating Visualizations

```python
import matplotlib.pyplot as plt

# Time series plot
fig, ax = plt.subplots(figsize=(12, 6))
ax.plot(data['date'], data['temperature'])
ax.set_xlabel('Date')
ax.set_ylabel('Temperature (°C)')
ax.set_title('Temperature Time Series')
plt.savefig('output/temperature_timeseries.png', dpi=300, bbox_inches='tight')
```

---

## AI Assistant Guidelines

### Before Starting Any Task

**⚠️ CRITICAL:** Always check the [Current Repository State](#current-repository-state) section first!

1. **Verify what actually exists** vs. what's documented as target structure
2. **Check recent commits** to understand recent changes
3. **Review the changelog** to see latest updates
4. **Understand the context** - is this a new repo or established codebase?

### When Working on This Codebase

1. **Always read before modifying**
   - Never propose changes to unread code
   - Understand existing patterns before adding new code
   - Check for existing utilities before creating new ones
   - Verify files exist before attempting to modify them

2. **Follow existing patterns**
   - Match the code style of surrounding code
   - Use established naming conventions
   - Reuse existing utilities and functions

3. **Data integrity is critical**
   - Validate all data transformations
   - Test edge cases thoroughly
   - Document data provenance
   - Never silently drop data

4. **Scientific accuracy**
   - Verify climate calculations against established methods
   - Use appropriate statistical tests
   - Document assumptions clearly
   - Cite sources for algorithms

5. **Incremental changes**
   - Make small, focused commits
   - Test after each change
   - Don't refactor unnecessarily
   - Keep solutions simple

### Security Considerations

- **No hardcoded credentials**: Use environment variables or config files
- **Validate user inputs**: Check file paths, parameter ranges
- **Safe file operations**: Use context managers for file I/O
- **API rate limits**: Respect rate limits when fetching external data

### Performance Considerations

- **Vectorize operations**: Use NumPy/pandas vectorized operations
- **Lazy loading**: Use chunking for large datasets
- **Memory management**: Be mindful of memory usage with large climate datasets
- **Caching**: Cache expensive computations when appropriate

### Common Pitfalls to Avoid

1. **Date/time handling**
   - Always use timezone-aware datetimes when relevant
   - Be careful with datetime arithmetic
   - Validate date ranges

2. **Units and conversions**
   - Always document units
   - Validate unit conversions
   - Be explicit about coordinate systems (lat/lon)

3. **Missing data**
   - Never ignore missing data
   - Document imputation methods
   - Validate interpolation assumptions

4. **Statistical tests**
   - Check assumptions (normality, independence)
   - Use appropriate significance levels
   - Account for multiple testing when relevant

### Useful Libraries for Climate Data

```python
# Core data handling
import pandas as pd           # Tabular data
import numpy as np           # Numerical operations
import xarray as xr          # Multi-dimensional labeled arrays

# Visualization
import matplotlib.pyplot as plt
import seaborn as sns
import cartopy               # Maps and geographic projections

# Climate-specific
import netCDF4              # NetCDF file handling
import cftime               # Non-standard calendars
import cf_units             # CF convention units

# Statistics
import scipy.stats as stats
import statsmodels.api as sm

# Geospatial
import geopandas as gpd
import rasterio
```

---

## Quick Reference

### Essential Commands

```bash
# Setup environment
python -m venv venv
source venv/bin/activate  # or venv\Scripts\activate on Windows
pip install -r requirements.txt

# Run tests
pytest tests/

# Check code style
flake8 src/ scripts/
black src/ scripts/ --check

# Format code
black src/ scripts/

# Run a script
python scripts/analysis/analyze_trends.py
```

### File Locations

- Configuration: `configs/config.yaml`
- Raw data: `data/raw/` (not in git)
- Processed data: `data/processed/` (not in git)
- Outputs: `data/output/` (not in git)
- Tests: `tests/`
- Documentation: `docs/`

---

## Changelog

This section tracks major updates to the codebase structure and conventions.

### 2025-12-06 (Update)
- Analyzed actual repository state
- Added "Current Repository State" section
- Clarified that documented structure is **target** structure
- Identified repository as newly initialized with minimal content
- Listed next steps for initial setup

### 2025-12-06 (Initial)
- Initial CLAUDE.md creation
- Established target directory structure
- Defined code conventions
- Added AI assistant guidelines

---

## Additional Resources

- [Climate Data Guide](https://climatedataguide.ucar.edu/)
- [Xarray Documentation](http://xarray.pydata.org/)
- [Pandas Time Series](https://pandas.pydata.org/docs/user_guide/timeseries.html)
- [CF Conventions](http://cfconventions.org/)

---

**Last Updated**: 2025-12-06 (Analyzed and updated to reflect actual repository state)
**Maintained By**: AI Assistants working on this repository
**Questions?**: Refer to this guide first, then consult project documentation

**Maintenance Note**: This document should be updated whenever:
- Directory structure changes
- New conventions are established
- Major dependencies are added
- Development workflow changes
- Repository reaches new milestones (e.g., first release, major refactoring)
