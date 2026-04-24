#!/usr/bin/env python3
"""
Setup script for ACrawler macOS application using py2app
This script packages the Python crawler application into a standalone macOS app.
"""

from setuptools import setup

APP = ['acrawler.py']
APP_NAME = 'ACrawler'
APP_VERSION = '1.0.0'
APP_SHORT_VERSION = '1.0'
APP_EXCLUDES = [
    'tkinter',
    'matplotlib',
    'numpy',
    'pandas',
    'PIL',
    'numpy',
    'scipy',
]
DATA_FILES = []
OPTIONS = {
    'argv_emulation': True,
    'compressed': True,
    'optimize': 2,
    'semi_standalone': True,
    'use_pythonpath': True,
    'excludes': APP_EXCLUDES,
    'dmg_options': [
        '--format', 'UDBZ',
        '--volname', 'ACrawler',
        '--window-pos', '200', '400',
        '--window-size', '540', '400',
        '--icon-size', '100',
        '--icon', 'ACrawler.icns', '140', '210',
    ],
}

setup(
    app=APP,
    data_files=DATA_FILES,
    options={'py2app': OPTIONS},
    setup_requires=['py2app', 'requests', 'beautifulsoup4', 'tldextract', 'lxml'],
)