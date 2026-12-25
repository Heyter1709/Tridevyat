# Подписи к голосам: из tools/rus_lines.py в scripts/core/rus.gd. Запуск из папки игры: python tools/rus_text.py
import json, sys; sys.path.insert(0, 'tools'); import rus_lines as R
D = {}
for b in R.B:
    for k, t in b: D.setdefault(k, []).append(t)
q = lambda x: json.dumps(x, ensure_ascii=False)
o = ["class_name Rus", "extends RefCounted", "## Слова древних русов: ключ и подписи. Собрано tools/rus_text.py из tools/rus_lines.py, править надо там. Звук: assets/voice/rus_<ключ>_<номер>.ogg", "const T := {"] + ['\t%s: %s,' % (q(k), q(v)) for k, v in D.items()] + ['}', '']
open('scripts/core/rus.gd', 'w', encoding='utf-8', newline='\n').write('\n'.join(o)); print(sum(map(len, D.values())), 'реплик')
