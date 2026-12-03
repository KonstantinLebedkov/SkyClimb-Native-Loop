"""Small, strict offline PEX interpreter. Engine natives are explicit mocks.
Executes emitted instructions; does not execute Papyrus source or claim game coverage.
"""
import copy
from pex_reader import read
def default(typ):
 t=typ.lower()
 if t.endswith('[]'):return None
 return 0 if t=='int' else 0.0 if t=='float' else False if t=='bool' else '' if t=='string' else None
def equal(a,b):
 if isinstance(a,str) and isinstance(b,str):return a.casefold()==b.casefold()
 if isinstance(a,list) or isinstance(b,list):return a is b
 return a==b
class VM:
 def __init__(self,path):
  self.j=read(path);self.obj=self.j['objects'][0];self.vars={n.lower():v[1] for n,t,f,v in self.obj['variables']}
  self.types={n.lower():t for n,t,f,v in self.obj['variables']};self.functions={f['name'].lower():f for f in self.j['functions']}
  self.props={p[0].lower():p[5] for p in self.obj['properties'] if p[4]&4}
  self.events=[];self.registered=set();self.pending=False;self.engine={};self.steps=0;self.cover=set();self.native_calls=[]
 def call(self,name,*params):
  f=self.functions.get(name.lower())
  if f is None:return self.native(name,list(params))
  assert len(params)==len(f['params']),(name,len(params),f['params'])
  local={n.lower():v for (n,t),v in zip(f['params'],params)}
  local.update({n.lower():default(t) for n,t in f['locals']})
  types=dict(self.types);types.update({n.lower():t for n,t in f['params']+f['locals']})
  def get(arg):
   t,v=arg
   if t==0:return None
   if t!=1:return v
   k=v.lower()
   if k=='self':return self
   if k in local:return local[k]
   if k in self.vars:return self.vars[k]
   if k=='::state':return ''
   raise AssertionError(('unbound',name,v))
  def put(arg,v):
   assert arg[0]==1
   k=arg[1].lower()
   if k in local:local[k]=v
   elif k in self.vars:self.vars[k]=v
   elif k=='::state':pass
   else:raise AssertionError(('unknown destination',name,k))
  i=0;budget=0
  while i<len(f['ops']):
   budget+=1;self.steps+=1;assert budget<2000000,('loop',name,i)
   self.cover.add((name.lower(),i));op,a=f['ops'][i];jump=None
   if op==0:pass
   elif op in [1,2,3,4,5,6,7,8,9]:
    x,y=get(a[1]),get(a[2]);v=x+y if op in [1,2] else x-y if op in [3,4] else x*y if op in [5,6] else int(x/y) if op==7 else x/y if op==8 else x%y
    put(a[0],v)
   elif op in [10,11,12]:put(a[0],not get(a[1]) if op==10 else -get(a[1]))
   elif op==13:put(a[0],get(a[1]))
   elif op==14:
    v=get(a[1]);t=types[a[0][1].lower()].lower()
    if t=='bool':v=bool(v)
    elif t=='int':v=int(v or 0)
    elif t=='float':v=float(v or 0)
    elif t=='string':v='None' if v is None else ('True' if v else 'False') if isinstance(v,bool) else str(v)
    put(a[0],v)
   elif op in [15,16,17,18,19]:
    x,y=get(a[1]),get(a[2]);v=equal(x,y) if op==15 else x<y if op==16 else x<=y if op==17 else x>y if op==18 else x>=y
    put(a[0],v)
   elif op==20:jump=i+get(a[0])
   elif op in [21,22]:
    if bool(get(a[0]))==(op==21):jump=i+get(a[1])
   elif op==23:
    method=a[0][1];obj=get(a[1]);args=[get(x) for x in a[3:]]
    assert obj is not None,('None method',name,method)
    value=obj.call(method,*args) if hasattr(obj,'call') else self.object_native(obj,method,args)
    put(a[2],value)
   elif op==24:put(a[1],self.native('Parent.'+a[0][1],[get(x) for x in a[2:]]))
   elif op==25:put(a[2],self.static(a[0][1],a[1][1],[get(x) for x in a[3:]]))
   elif op==26:return get(a[0])
   elif op==27:put(a[0],get(a[1])+get(a[2]))
   elif op==28:
    obj=get(a[1]);prop=a[0][1].lower()
    if prop in obj.props:value=obj.vars[obj.props[prop].lower()]
    else:value=obj.call(a[0][1]+'.get')
    put(a[2],value)
   elif op==29:
    obj=get(a[1]);prop=a[0][1].lower()
    obj.vars[obj.props[prop].lower() if prop in obj.props else 'inherited.'+prop]=get(a[2])
   elif op==30:
    t=types[a[0][1].lower()][:-2];put(a[0],[default(t) for _ in range(get(a[1]))])
   elif op==31:put(a[0],len(get(a[1])) if get(a[1]) is not None else 0)
   elif op==32:
    arr=get(a[1]);index=get(a[2]);assert 0<=index<len(arr),(name,index,len(arr));put(a[0],arr[index])
   elif op==33:
    arr=get(a[0]);index=get(a[1]);assert 0<=index<len(arr),(name,index,len(arr));arr[index]=get(a[2])
   elif op in [34,35]:
    arr=get(a[0]);v=get(a[2]);start=get(a[3]);value=-1
    seq=range(start,len(arr)) if op==34 else range(len(arr)-1 if start==-1 else start,-1,-1)
    for j in seq:
     if equal(arr[j],v):value=j;break
    put(a[1],value)
   else:raise AssertionError(('unsupported',op))
   i=jump if jump is not None else i+1
  return None
 def static(self,cls,name,args):
  key=(cls+'.'+name).lower();self.native_calls.append((key,args))
  if key in self.engine:return self.engine[key](*args)
  if cls.lower()=='utility' and name.lower().startswith('create'):
   typ=name[6:-5];return [args[1] if len(args)>1 else default(typ) for _ in range(args[0])]
  if key=='stringutil.getlength':return len(args[0].encode('utf-8'))
  if key=='stringutil.getnthchar':return args[0].encode('utf-8')[args[1]:args[1]+1]
  if key=='stringutil.asord':
   b=args[0][0] if isinstance(args[0],bytes) and args[0] else ord(args[0]) if args[0] else 0
   return b-256 if b>=128 else b
  if key=='stringutil.substring':return args[0][args[1]:args[1]+args[2]] if len(args)>2 and args[2] else args[0][args[1]:]
  if key in ['utility.isinmenumode','ui.istextinputenabled','ui.ismenuopen','easywheelapi.iswheelopen']:return False
  if key in ['utility.waitmenumode','utility.wait']:return None
  raise AssertionError(('unknown static',key,args))
 def native(self,name,args):
  n=name.lower();self.native_calls.append((n,args))
  if n in self.engine:return self.engine[n](*args)
  if n=='sendmodevent':self.events.append(tuple(args));return None
  if n=='unregisterforallkeys':self.registered.clear();return None
  if n=='registerforkey':self.registered.add(args[0]);return None
  if n=='unregisterforupdate':self.pending=False;return None
  if n=='registerforsingleupdate':self.pending=True;return None
  raise AssertionError(('unknown native',name,args))
 def object_native(self,obj,name,args):raise AssertionError(('unknown object',obj,name,args))
