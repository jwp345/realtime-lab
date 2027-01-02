from pathlib import Path
import sys

root=Path(sys.argv[1])
source=Path(sys.argv[2])
s=source.read_text()
def edit(old,new):
    global s
    assert s.count(old)==1, old
    s=s.replace(old,new)

edit('boolean dropped;\n                do {','''boolean dropped;
                boolean ok;
                do {
                    int bound=0, raw=-1, used=-1;''')
edit('dropped = ThreadLocalRandom.current().nextInt(1 << backOffFactor) != 0;',
     '''bound = 1 << backOffFactor;
                        raw = ThreadLocalRandom.current().nextInt(bound);
                        used = lab.Events.replay ? lab.Events.decide(hint, raw) : raw;
                        dropped = used != 0;''')
edit('                } while (!headUpdater.compareAndSet(this, oldHead, newHead));',
     '''                    if (lab.Events.replay) lab.Events.before(numElements, hint);
                    ok = headUpdater.compareAndSet(this, oldHead, newHead);
                    lab.Events.after(numElements, hint, bound, raw, used, ok, newHead.pos + 1);
                } while (!ok);''')
(root/'ResourceLeakDetector.java').write_text(s)
s=Path('kernel_lab/be/Leaks.java').read_text()
edit('int total=0;', 'int total=0; Events.load();')
edit('for(int i=0;i<n;i++) produce(s,i);','''for(int i=0;i<n;i++) {
                    if(s.equals("churn")) Events.start(i);
                    produce(s,i);
                    Events.current=-1;
                }''')
edit('if(reports.isEmpty()', 'Events.save(args[0]);\n        if(reports.isEmpty()')
(root/'Leaks.java').write_text(s)
