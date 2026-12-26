import sys, os, traceback, importlib
sys.path.insert(0, os.path.dirname(__file__))
args = sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
reg = {}
for m in ('m_heroes', 'm_enemies', 'm_bosses', 'm_weapons', 'm_props', 'm_hub', 'm_fx', 'm_items', 'm_extra', 'm_more', 'm_dress', 'm_lands', 'm_bosses2', 'm_v4', 'm_pets', 'm_yasch', 'm_oak', 'm_v61'):
    if os.path.exists(os.path.join(os.path.dirname(__file__), m+'.py')): reg.update(importlib.import_module(m).all_models())
total = 0; bad = []
for n, f in reg.items():
    if args and not any(n.startswith(a) for a in args): continue
    try: total += f().build(os.path.join(os.path.dirname(__file__),'..','icon_models') if n.split('_')[0] in ('it','sp','ab') else None)
    except Exception: bad.append(n); traceback.print_exc()
print('TOTAL', total, 'tris; models', len(reg), 'BAD', bad)
