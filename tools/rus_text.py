# Подписи к голосам: из tools/rus_lines.py и tools/rus_lines6.py в scripts/core/rus.gd. Запуск из папки игры: python tools/rus_text.py
import json, sys; sys.path.insert(0, 'tools'); import rus_lines as R, rus_lines6 as S
D = {}; F = {}
for b in R.B:
    for k, t in b:
        if k != 'b_zhar': D.setdefault(k, []).append(t) # Жар-птицу теперь озвучивает женский голос
for v, L in S.P:
    for k, t in L: (F if v == 'f' else D).setdefault({'m': '', 'f': '', 'y': 'b_', 'z': 'b_', 't': 'oak_'}[v] + k, []).append(t)
q = lambda x: json.dumps(x, ensure_ascii=False)
row = lambda d: ['\t%s: %s,' % (q(k), q(v)) for k, v in d.items()]
o = ["class_name Rus", "extends RefCounted", "## Слова древних русов: ключ и подписи. Собрано tools/rus_text.py из tools/rus_lines*.py, править надо там. Звук: assets/voice/rus_<ключ>_<номер>.ogg, у героинь rusf_", "const T := {"] + row(D) + ['}', '## То же женским голосом', 'const F := {'] + row(F) + ['}', '']
open('scripts/core/rus.gd', 'w', encoding='utf-8', newline='\n').write('\n'.join(o)); print(sum(map(len, D.values())), 'мужских и сказочных,', sum(map(len, F.values())), 'женских')
import os
miss = [f'{p}_{k}_{i}' for p, d in (('rus', D), ('rusf', F)) for k, v in d.items() for i in range(len(v)) if not os.path.exists(f'assets/voice/{p}_{k}_{i}.ogg')]; print('нет записей:', miss or 'все на месте')
