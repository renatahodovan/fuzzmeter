# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Read-only run monitoring endpoint.'''

from flask import Blueprint, current_app, jsonify, request

from ..services.monitor_service import monitor_payload
from ._common import run_dirs

bp = Blueprint('monitor', __name__)


@bp.get('/api/monitor')
def api_monitor():
    response = jsonify(monitor_payload(run_dirs()))
    response.headers['Cache-Control'] = 'no-store'
    origin = current_app.config.get('MONITOR_ORIGIN')
    if origin and request.headers.get('Origin') == origin:
        response.headers['Access-Control-Allow-Origin'] = origin
        response.headers['Vary'] = 'Origin'
    return response
