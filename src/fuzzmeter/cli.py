# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Command line entrypoints for fuzzmeter runs and the local web UI.'''

from __future__ import annotations

import argparse
import logging
import os
import re
import subprocess

from pathlib import Path
from urllib.parse import urlsplit

logging.basicConfig(format='%(asctime)s - %(levelname)-7s - %(name)s - %(message)s',
                    datefmt='%Y-%m-%d %H:%M:%S')
logger = logging.getLogger('fuzzmeter')


def _resolve_resource_dirs(
    values: list[list[Path]] | None,
    *,
    checkout_subdir: str,
    label: str,
) -> dict[str, Path]:
    checkout_dir = Path.cwd().resolve() / checkout_subdir
    paths = [path for group in values for path in group] if values else list(checkout_dir.iterdir())
    dirs: dict[str, Path] = {}
    for value in paths:
        path = value.expanduser().resolve()
        if not path.exists():
            raise FileNotFoundError(f'{label} directory does not exist: {path}')
        if not path.is_dir():
            continue
        if path.name == '__pycache__':
            continue
        previous = dirs.get(path.name)
        if previous is not None and previous != path:
            raise ValueError(f'Duplicate {label.lower()} name {path.name!r}: {previous} and {path}')
        dirs[path.name] = path
    return dirs


def _resolve_run_dir(value: Path) -> Path:
    run_dir = value.expanduser().resolve()
    if not run_dir.is_dir():
        raise NotADirectoryError(f'Run directory is not a directory: {run_dir}')
    if not (run_dir / 'fuzzmeter.db').is_file():
        raise FileNotFoundError(f'Run directory does not contain fuzzmeter.db: {run_dir}')
    return run_dir


def _resolve_run_dirs(values: list[list[Path]]) -> tuple[Path, ...]:
    run_dirs: dict[str, Path] = {}
    for value in (path for group in values for path in group):
        root = value.expanduser().resolve()
        if not root.is_dir():
            raise NotADirectoryError(f'Run directory is not a directory: {root}')
        candidates = (root,) if (root / 'fuzzmeter.db').is_file() else root.iterdir()
        for candidate in candidates:
            if not candidate.is_dir() or not (candidate / 'fuzzmeter.db').is_file():
                continue
            run_dir = candidate.resolve()
            if run_dir.name in run_dirs:
                raise ValueError(f'Duplicate run directory name: {run_dir.name}')
            run_dirs[run_dir.name] = run_dir
    return tuple(run_dirs.values())


def _docker_command_available(*args: str) -> bool:
    try:
        result = subprocess.run(
            ['docker', *args],
            check=False,
            capture_output=True,
            text=True,
            timeout=10,
        )
    except (FileNotFoundError, subprocess.TimeoutExpired):
        return False
    return result.returncode == 0


def _execute_run(parser, args):
    from .config import load_campaign_config
    from .run.runner import run_experiment

    if not _docker_command_available('version') or not _docker_command_available('buildx', 'version'):
        logger.error('Docker or Docker Buildx is not available.'
                        'Ensure that they are installed, start Docker and retry.')
        return 1

    config_path = args.config.expanduser().resolve()
    if not config_path.is_file():
        parser.error(f'Config file is not a file: {config_path}')

    if args.label and not re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9_-]*', args.label):
        parser.error('Label must start with a letter or digit and contain only ASCII letters, digits, "_", or "-"')

    try:
        config_src = config_path.read_text(encoding='utf-8')
        fuzzer_dirs = _resolve_resource_dirs(args.fuzzers, checkout_subdir='fuzzers', label='Fuzzer')
        benchmark_dirs = _resolve_resource_dirs(args.benchmarks, checkout_subdir='benchmarks', label='Benchmark')
        if not fuzzer_dirs:
            raise NotADirectoryError('No fuzzer directories were configured.')
        if not benchmark_dirs:
            raise NotADirectoryError('No benchmark directories were configured.')
        campaign_config = load_campaign_config(
            fuzzer_dirs=fuzzer_dirs,
            benchmark_dirs=benchmark_dirs,
            text=config_src,
        )
    except (OSError, TypeError, ValueError) as exc:
        parser.error(str(exc))

    out_root = args.out.expanduser().resolve()
    if out_root.exists() and not out_root.is_dir():
        parser.error(f'Output directory is not a directory: {out_root}')
    out_root.mkdir(parents=True, exist_ok=True)
    os.environ['FM_OUT_SRC'] = str(out_root)

    try:
        logger.info('Start experiment')
        run_dir = run_experiment(
            campaign_config,
            out_root=out_root,
            config_src=config_src,
            label=args.label,
            generate_static_report=True,
        )
    except KeyboardInterrupt:
        logger.warning('Interrupted by user')
        return 130

    logger.info('Experiment completed: %s', run_dir)
    logger.info('Static report generated to: %s', run_dir / 'report')
    return 0


def _execute_report(args):
    from .reporting import write_report

    try:
        run_dir = _resolve_run_dir(args.run_dir)
    except OSError as exc:
        logger.error('Invalid run directory: %s', exc)
        return 1
    out_dir = args.out_dir.expanduser().resolve() if args.out_dir else run_dir / 'report'
    report_dir = write_report(run_dir, out_dir=out_dir)
    logger.info('Static report generated to: %s', report_dir)
    return 0


def _execute_serve(args):
    try:
        if args.monitor_origin:
            origin = urlsplit(args.monitor_origin)
            if (origin.scheme not in ('http', 'https') or not origin.netloc or origin.path or
                    origin.query or origin.fragment or origin.username or origin.password):
                raise ValueError('monitor origin must be an HTTP(S) origin without a path')
        run_dirs = _resolve_run_dirs(args.root)
    except OSError as exc:
        logger.error('Invalid run directory: %s', exc)
        return 1
    except ValueError as exc:
        logger.error('Invalid run directories: %s', exc)
        return 1

    from .web.app import create_app

    if args.debug:
        os.environ['FM_WEB_DEBUG'] = '1'

    create_app(run_dirs, run_dirs_provider=lambda: _resolve_run_dirs(args.root),
               monitor_origin=args.monitor_origin).run(host=args.host, port=args.port, debug=args.debug)
    return 0


def main(argv: list[str] | None = None) -> int:
    '''Run fuzzmeter commands from the host.'''
    ap = argparse.ArgumentParser(prog='fuzzmeter')
    ap.add_argument(
        '-l',
        '--log-level',
        choices=('CRITICAL', 'ERROR', 'WARNING', 'INFO', 'DEBUG'),
        default='INFO',
        help='Log level',
    )

    sub = ap.add_subparsers(dest='cmd', required=True)

    ap_run = sub.add_parser('run',
                            help='Run fuzzing config and export a static report on success')
    ap_run.add_argument('--config', type=Path, required=True,
                        help='Host path to the config YAML')
    ap_run.add_argument('--out', type=Path, default=Path('out'),
                        help='Host output directory')
    ap_run.add_argument('--label', type=str,
                        help='Human-readable label for this run')
    ap_run.add_argument('--fuzzers', type=Path, action='append', nargs='+',
                        metavar='FUZZER_DIR', help='Fuzzer definition directories')
    ap_run.add_argument('--benchmarks', type=Path, action='append', nargs='+',
                        metavar='BENCHMARK_DIR', help='Benchmark definition directories')

    ap_report = sub.add_parser('report', help='Generate a static report for an existing run')
    ap_report.add_argument('run_dir', type=Path,
                           help='Run directory containing fuzzmeter.db')
    ap_report.add_argument('--out', dest='out_dir', type=Path, default=None,
                           help='Report output directory')
    ap_srv = sub.add_parser('serve', help='Run the dynamic DB-backed web UI')
    ap_srv.add_argument('--root', type=Path, action='append', nargs='+', required=True,
                        metavar='RUN_DIR', help='Run directories or output roots containing run directories')
    ap_srv.add_argument('--monitor-origin', help='Allowed origin for the read-only monitor API')
    ap_srv.add_argument('--host', default='0.0.0.0',
                        help='Host interface for the web UI')
    ap_srv.add_argument('--port', type=int, default=8000,
                        help='Port for the web UI')
    ap_srv.add_argument('--debug', action='store_true',
                        help='Run the web UI in Flask debug mode')

    args = ap.parse_args(argv)
    logger.setLevel(getattr(logging, args.log_level))
    os.environ['FM_LOG_LEVEL'] = args.log_level

    if args.cmd == 'run':
        return _execute_run(ap, args)

    if args.cmd == 'report':
        return _execute_report(args)

    if args.cmd == 'serve':
        return _execute_serve(args)

    return 1


if __name__ == '__main__':
    main()
