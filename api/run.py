"""
HealthMate AI - Server Execution Script
Starts the API on 0.0.0.0:5000 using Waitress production WSGI server on Windows
(or Flask development server if run with --debug).
"""

import os
import sys

current_dir = os.path.dirname(os.path.abspath(__file__))
if current_dir not in sys.path:
    sys.path.insert(0, current_dir)

from app import app

if __name__ == "__main__":
    port = int(os.environ.get("PORT", 5000))
    print("=" * 65)
    print(f" Starting HealthMate AI Server on http://0.0.0.0:{port}")
    print(f" Local access:            http://127.0.0.1:{port}")
    print(f" Android Emulator access: http://10.0.2.2:{port}")
    print("=" * 65)

    if "--debug" in sys.argv:
        app.run(host="0.0.0.0", port=port, debug=True)
    else:
        try:
            from waitress import serve
            print("Serving with Waitress production WSGI server...")
            serve(app, host="0.0.0.0", port=port)
        except ImportError:
            print("Waitress not available; falling back to app.run...")
            app.run(host="0.0.0.0", port=port, debug=False)
