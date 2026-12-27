(function dartProgram(){function copyProperties(a,b){var t=Object.keys(a)
for(var s=0;s<t.length;s++){var r=t[s]
b[r]=a[r]}}function mixinPropertiesHard(a,b){var t=Object.keys(a)
for(var s=0;s<t.length;s++){var r=t[s]
if(!b.hasOwnProperty(r)){b[r]=a[r]}}}function mixinPropertiesEasy(a,b){Object.assign(b,a)}var z=function(){var t=function(){}
t.prototype={p:{}}
var s=new t()
if(!(Object.getPrototypeOf(s)&&Object.getPrototypeOf(s).p===t.prototype.p))return false
try{if(typeof navigator!="undefined"&&typeof navigator.userAgent=="string"&&navigator.userAgent.indexOf("Chrome/")>=0)return true
if(typeof version=="function"&&version.length==0){var r=version()
if(/^\d+\.\d+\.\d+\.\d+$/.test(r))return true}}catch(q){}return false}()
function inherit(a,b){a.prototype.constructor=a
a.prototype["$i"+a.name]=a
if(b!=null){if(z){Object.setPrototypeOf(a.prototype,b.prototype)
return}var t=Object.create(b.prototype)
copyProperties(a.prototype,t)
a.prototype=t}}function inheritMany(a,b){for(var t=0;t<b.length;t++){inherit(b[t],a)}}function mixinEasy(a,b){mixinPropertiesEasy(b.prototype,a.prototype)
a.prototype.constructor=a}function mixinHard(a,b){mixinPropertiesHard(b.prototype,a.prototype)
a.prototype.constructor=a}function lazy(a,b,c,d){var t=a
a[b]=t
a[c]=function(){if(a[b]===t){a[b]=d()}a[c]=function(){return this[b]}
return a[b]}}function lazyFinal(a,b,c,d){var t=a
a[b]=t
a[c]=function(){if(a[b]===t){var s=d()
if(a[b]!==t){A.fo(b)}a[b]=s}var r=a[b]
a[c]=function(){return r}
return r}}function makeConstList(a,b){if(b!=null)A.k(a,b)
a.$flags=7
return a}function convertToFastObject(a){function t(){}t.prototype=a
new t()
return a}function convertAllToFastObject(a){for(var t=0;t<a.length;++t){convertToFastObject(a[t])}}var y=0
function instanceTearOffGetter(a,b){var t=null
return a?function(c){if(t===null)t=A.cn(b)
return new t(c,this)}:function(){if(t===null)t=A.cn(b)
return new t(this,null)}}function staticTearOffGetter(a){var t=null
return function(){if(t===null)t=A.cn(a).prototype
return t}}var x=0
function tearOffParameters(a,b,c,d,e,f,g,h,i,j){if(typeof h=="number"){h+=x}return{co:a,iS:b,iI:c,rC:d,dV:e,cs:f,fs:g,fT:h,aI:i||0,nDA:j}}function installStaticTearOff(a,b,c,d,e,f,g,h){var t=tearOffParameters(a,true,false,c,d,e,f,g,h,false)
var s=staticTearOffGetter(t)
a[b]=s}function installInstanceTearOff(a,b,c,d,e,f,g,h,i,j){c=!!c
var t=tearOffParameters(a,false,c,d,e,f,g,h,i,!!j)
var s=instanceTearOffGetter(c,t)
a[b]=s}function setOrUpdateInterceptorsByTag(a){var t=v.interceptorsByTag
if(!t){v.interceptorsByTag=a
return}copyProperties(a,t)}function setOrUpdateLeafTags(a){var t=v.leafTags
if(!t){v.leafTags=a
return}copyProperties(a,t)}function updateTypes(a){var t=v.types
var s=t.length
t.push.apply(t,a)
return s}function updateHolder(a,b){copyProperties(b,a)
return a}var hunkHelpers=function(){var t=function(a,b,c,d,e){return function(f,g,h,i){return installInstanceTearOff(f,g,a,b,c,d,[h],i,e,false)}},s=function(a,b,c,d){return function(e,f,g,h){return installStaticTearOff(e,f,a,b,c,[g],h,d)}}
return{inherit:inherit,inheritMany:inheritMany,mixin:mixinEasy,mixinHard:mixinHard,installStaticTearOff:installStaticTearOff,installInstanceTearOff:installInstanceTearOff,_instance_0u:t(0,0,null,["$0"],0),_instance_1u:t(0,1,null,["$1"],0),_instance_2u:t(0,2,null,["$2"],0),_instance_0i:t(1,0,null,["$0"],0),_instance_1i:t(1,1,null,["$1"],0),_instance_2i:t(1,2,null,["$2"],0),_static_0:s(0,null,["$0"],0),_static_1:s(1,null,["$1"],0),_static_2:s(2,null,["$2"],0),makeConstList:makeConstList,lazy:lazy,lazyFinal:lazyFinal,updateHolder:updateHolder,convertToFastObject:convertToFastObject,updateTypes:updateTypes,setOrUpdateInterceptorsByTag:setOrUpdateInterceptorsByTag,setOrUpdateLeafTags:setOrUpdateLeafTags}}()
function initializeDeferredHunk(a){x=v.types.length
a(hunkHelpers,v,w,$)}var J={
cr(a,b,c,d){return{i:a,p:b,e:c,x:d}},
co(a){var t,s,r,q,p,o="_$dart_js",n=a[v.dispatchPropertyName]
if(n==null)if($.cp==null){A.fg()
n=a[v.dispatchPropertyName]}if(n!=null){t=n.p
if(!1===t)return n.i
if(!0===t)return a
s=Object.getPrototypeOf(a)
if(t===s)return n.i
if(n.e===s)throw A.a(A.cN("Return interceptor for "+A.f(t(a,n))))}r=a.constructor
if(r==null)q=null
else{p=$.bN
if(p==null)p=$.bN=A.c5(o)
q=r[p]}if(q!=null)return q
q=A.fk(a)
if(q!=null)return q
if(typeof a=="function")return B.K
t=Object.getPrototypeOf(a)
if(t==null)return B.q
if(t===Object.prototype)return B.q
if(typeof r=="function"){p=$.bN
if(p==null)p=$.bN=A.c5(o)
Object.defineProperty(r,p,{value:B.f,enumerable:false,writable:true,configurable:true})
return B.f}return B.f},
S(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.Z.prototype
return J.ae.prototype}if(typeof a=="string")return J.a_.prototype
if(a==null)return J.ad.prototype
if(typeof a=="boolean")return J.aW.prototype
if(Array.isArray(a))return J.h.prototype
if(typeof a!="object"){if(typeof a=="function")return J.E.prototype
if(typeof a=="symbol")return J.aj.prototype
if(typeof a=="bigint")return J.ag.prototype
return a}if(a instanceof A.d)return a
return J.co(a)},
fb(a){if(typeof a=="string")return J.a_.prototype
if(a==null)return a
if(Array.isArray(a))return J.h.prototype
if(typeof a!="object"){if(typeof a=="function")return J.E.prototype
if(typeof a=="symbol")return J.aj.prototype
if(typeof a=="bigint")return J.ag.prototype
return a}if(a instanceof A.d)return a
return J.co(a)},
da(a){if(a==null)return a
if(Array.isArray(a))return J.h.prototype
if(typeof a!="object"){if(typeof a=="function")return J.E.prototype
if(typeof a=="symbol")return J.aj.prototype
if(typeof a=="bigint")return J.ag.prototype
return a}if(a instanceof A.d)return a
return J.co(a)},
fc(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.Z.prototype
return J.ae.prototype}if(a==null)return a
if(!(a instanceof A.d))return J.a2.prototype
return a},
ct(a,b){if(a==null)return b==null
if(typeof a!="object")return b!=null&&a===b
return J.S(a).H(a,b)},
cd(a){return J.S(a).gk(a)},
dz(a){return J.da(a).gav(a)},
cu(a){return J.da(a).gp(a)},
dA(a){return J.S(a).gq(a)},
dB(a){if(typeof a==="number")return a>0?1:a<0?-1:a
return J.fc(a).ga7(a)},
aK(a){return J.S(a).h(a)},
aU:function aU(){},
aW:function aW(){},
ad:function ad(){},
ai:function ai(){},
F:function F(){},
b4:function b4(){},
a2:function a2(){},
E:function E(){},
ag:function ag(){},
aj:function aj(){},
h:function h(a){this.$ti=a},
aV:function aV(){},
bp:function bp(a){this.$ti=a},
aL:function aL(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
af:function af(){},
Z:function Z(){},
ae:function ae(){},
a_:function a_(){}},A={ce:function ce(){},
cE(a){return new A.aZ("Field '"+a+"' has been assigned during initialization.")},
cq(a){var t,s
for(t=$.Q.length,s=0;s<t;++s)if(a===$.Q[s])return!0
return!1},
dM(){return new A.aw("No element")},
aZ:function aZ(a){this.a=a},
ab:function ab(){},
b0:function b0(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
aS:function aS(){},
dj(a){var t=A.di(a)
if(t!=null)return t
return"minified:"+a},
fI(a,b){var t
if(b!=null){t=b.x
if(t!=null)return t}return u.p.b(a)},
f(a){var t
if(typeof a=="string")return a
if(typeof a=="number"){if(a!==0)return""+a}else if(!0===a)return"true"
else if(!1===a)return"false"
else if(a==null)return"null"
t=J.aK(a)
return t},
ar(a){var t,s=$.cF
if(s==null)s=$.cF=Symbol("identityHashCode")
t=a[s]
if(t==null){t=Math.random()*0x3fffffff|0
a[s]=t}return t},
b5(a){var t,s,r,q
if(a instanceof A.d)return A.q(A.aJ(a),null)
t=J.S(a)
if(t===B.H||t===B.L||u.o.b(a)){s=B.h(a)
if(s!=="Object"&&s!=="")return s
r=a.constructor
if(typeof r=="function"){q=r.name
if(typeof q=="string"&&q!=="Object"&&q!=="")return q}}return A.q(A.aJ(a),null)},
dQ(a){var t,s,r
if(typeof a=="number"||A.cm(a))return J.aK(a)
if(typeof a=="string")return JSON.stringify(a)
if(a instanceof A.J)return a.h(0)
t=$.dy()
for(s=0;s<1;++s){r=t[s].b8(a)
if(r!=null)return r}return"Instance of '"+A.b5(a)+"'"},
dR(a,b,c){var t,s,r,q
if(c<=500&&b===0&&c===a.length)return String.fromCharCode.apply(null,a)
for(t=b,s="";t<c;t=r){r=t+500
q=r<c?r:c
s+=String.fromCharCode.apply(null,a.subarray(t,q))}return s},
n(a){var t
if(a<=65535)return String.fromCharCode(a)
if(a<=1114111){t=a-65536
return String.fromCharCode((B.c.B(t,10)|55296)>>>0,t&1023|56320)}throw A.a(A.at(a,0,1114111,null,null))},
f7(a){return new A.D(!0,a,null,null)},
a(a){return A.m(a,new Error())},
m(a,b){var t
if(a==null)a=new A.ay()
b.dartException=a
t=A.fp
if("defineProperty" in Object){Object.defineProperty(b,"message",{get:t})
b.name=""}else b.toString=t
return b},
fp(){return J.aK(this.dartException)},
a8(a,b){throw A.m(a,b==null?new Error():b)},
I(a,b,c){var t
if(b==null)b=0
if(c==null)c=0
t=Error()
A.a8(A.eE(a,b,c),t)},
eE(a,b,c){var t,s,r,q,p,o,n,m,l
if(typeof b=="string")t=b
else{s="[]=;add;removeWhere;retainWhere;removeRange;setRange;setInt8;setInt16;setInt32;setUint8;setUint16;setUint32;setFloat32;setFloat64".split(";")
r=s.length
q=b
if(q>r){c=q/r|0
q%=r}t=s[q]}p=typeof c=="string"?c:"modify;remove from;add to".split(";")[c]
o=u.j.b(a)?"list":"ByteData"
n=a.$flags|0
m="a "
if((n&4)!==0)l="constant "
else if((n&2)!==0){l="unmodifiable "
m="an "}else l=(n&1)!==0?"fixed-length ":""
return new A.az("'"+t+"': Cannot "+p+" "+m+l+o)},
dg(a){throw A.a(A.V(a))},
C(a){var t,s,r,q,p,o
a=A.fn(a.replace(String({}),"$receiver$"))
t=a.match(/\\\$[a-zA-Z]+\\\$/g)
if(t==null)t=A.k([],u.s)
s=t.indexOf("\\$arguments\\$")
r=t.indexOf("\\$argumentsExpr\\$")
q=t.indexOf("\\$expr\\$")
p=t.indexOf("\\$method\\$")
o=t.indexOf("\\$receiver\\$")
return new A.bI(a.replace(new RegExp("\\\\\\$arguments\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$argumentsExpr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$expr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$method\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$receiver\\\\\\$","g"),"((?:x|[^x])*)"),s,r,q,p,o)},
bJ(a){return function($expr$){var $argumentsExpr$="$arguments$"
try{$expr$.$method$($argumentsExpr$)}catch(t){return t.message}}(a)},
cM(a){return function($expr$){try{$expr$.$method$}catch(t){return t.message}}(a)},
cf(a,b){var t=b==null,s=t?null:b.method
return new A.aX(a,s,t?null:b.receiver)},
fq(a){if(a==null)return new A.bu(a)
if(typeof a!=="object")return a
if("dartException" in a)return A.U(a,a.dartException)
return A.f6(a)},
U(a,b){if(u.C.b(b))if(b.$thrownJsError==null)b.$thrownJsError=a
return b},
f6(a){var t,s,r,q,p,o,n,m,l,k,j,i,h
if(!("message" in a))return a
t=a.message
if("number" in a&&typeof a.number=="number"){s=a.number
r=s&65535
if((B.c.B(s,16)&8191)===10)switch(r){case 438:return A.U(a,A.cf(A.f(t)+" (Error "+r+")",null))
case 445:case 5007:A.f(t)
return A.U(a,new A.aq())}}if(a instanceof TypeError){q=$.dl()
p=$.dm()
o=$.dn()
n=$.dp()
m=$.ds()
l=$.dt()
k=$.dr()
$.dq()
j=$.dv()
i=$.du()
h=q.n(t)
if(h!=null)return A.U(a,A.cf(t,h))
else{h=p.n(t)
if(h!=null){h.method="call"
return A.U(a,A.cf(t,h))}else if(o.n(t)!=null||n.n(t)!=null||m.n(t)!=null||l.n(t)!=null||k.n(t)!=null||n.n(t)!=null||j.n(t)!=null||i.n(t)!=null)return A.U(a,new A.aq())}return A.U(a,new A.ba(typeof t=="string"?t:""))}if(a instanceof RangeError){if(typeof t=="string"&&t.indexOf("call stack")!==-1)return new A.av()
t=function(b){try{return String(b)}catch(g){}return null}(a)
return A.U(a,new A.D(!1,null,null,typeof t=="string"?t.replace(/^RangeError:\s*/,""):t))}if(typeof InternalError=="function"&&a instanceof InternalError)if(typeof t=="string"&&t==="too much recursion")return new A.av()
return a},
dd(a){if(a==null)return J.cd(a)
if(typeof a=="object")return A.ar(a)
return J.cd(a)},
f8(a){if(typeof a=="number")return B.b.gk(a)
if(a instanceof A.be)return A.ar(a)
return A.dd(a)},
d9(a,b){var t,s,r,q=a.length
for(t=0;t<q;t=r){s=t+1
r=s+1
b.aB(0,a[t],a[s])}return b},
dI(a1){var t,s,r,q,p,o,n,m,l,k,j=a1.co,i=a1.iS,h=a1.iI,g=a1.nDA,f=a1.aI,e=a1.fs,d=a1.cs,c=e[0],b=d[0],a=j[c],a0=a1.fT
a0.toString
t=i?Object.create(new A.bG().constructor.prototype):Object.create(new A.a9(null,null).constructor.prototype)
t.$initialize=t.constructor
s=i?function static_tear_off(){this.$initialize()}:function tear_off(a2,a3){this.$initialize(a2,a3)}
t.constructor=s
s.prototype=t
t.$_name=c
t.$_target=a
r=!i
if(r)q=A.cA(c,a,h,g)
else{t.$static_name=c
q=a}t.$S=A.dE(a0,i,h)
t[b]=q
for(p=q,o=1;o<e.length;++o){n=e[o]
if(typeof n=="string"){m=j[n]
l=n
n=m}else l=""
k=d[o]
if(k!=null){if(r)n=A.cA(l,n,h,g)
t[k]=n}if(o===f)p=n}t.$C=p
t.$R=a1.rC
t.$D=a1.dV
return s},
dE(a,b,c){if(typeof a=="number")return a
if(typeof a=="string"){if(b)throw A.a("Cannot compute signature for static tearoff.")
return function(d,e){return function(){return e(this,d)}}(a,A.dC)}throw A.a("Error in functionType of tearoff")},
dF(a,b,c,d){var t=A.cz
switch(b?-1:a){case 0:return function(e,f){return function(){return f(this)[e]()}}(c,t)
case 1:return function(e,f){return function(g){return f(this)[e](g)}}(c,t)
case 2:return function(e,f){return function(g,h){return f(this)[e](g,h)}}(c,t)
case 3:return function(e,f){return function(g,h,i){return f(this)[e](g,h,i)}}(c,t)
case 4:return function(e,f){return function(g,h,i,j){return f(this)[e](g,h,i,j)}}(c,t)
case 5:return function(e,f){return function(g,h,i,j,k){return f(this)[e](g,h,i,j,k)}}(c,t)
default:return function(e,f){return function(){return e.apply(f(this),arguments)}}(d,t)}},
cA(a,b,c,d){if(c)return A.dH(a,b,d)
return A.dF(b.length,d,a,b)},
dG(a,b,c,d){var t=A.cz,s=A.dD
switch(b?-1:a){case 0:throw A.a(new A.b7("Intercepted function with no arguments."))
case 1:return function(e,f,g){return function(){return f(this)[e](g(this))}}(c,s,t)
case 2:return function(e,f,g){return function(h){return f(this)[e](g(this),h)}}(c,s,t)
case 3:return function(e,f,g){return function(h,i){return f(this)[e](g(this),h,i)}}(c,s,t)
case 4:return function(e,f,g){return function(h,i,j){return f(this)[e](g(this),h,i,j)}}(c,s,t)
case 5:return function(e,f,g){return function(h,i,j,k){return f(this)[e](g(this),h,i,j,k)}}(c,s,t)
case 6:return function(e,f,g){return function(h,i,j,k,l){return f(this)[e](g(this),h,i,j,k,l)}}(c,s,t)
default:return function(e,f,g){return function(){var r=[g(this)]
Array.prototype.push.apply(r,arguments)
return e.apply(f(this),r)}}(d,s,t)}},
dH(a,b,c){var t,s
if($.cx==null)$.cx=A.cw("interceptor")
if($.cy==null)$.cy=A.cw("receiver")
t=b.length
s=A.dG(t,c,a,b)
return s},
cn(a){return A.dI(a)},
dC(a,b){return A.c0(v.typeUniverse,A.aJ(a.a),b)},
cz(a){return a.a},
dD(a){return a.b},
cw(a){var t,s,r,q=new A.a9("receiver","interceptor"),p=Object.getOwnPropertyNames(q)
p.$flags=1
t=p
for(p=t.length,s=0;s<p;++s){r=t[s]
if(q[r]===a)return r}throw A.a(A.bj("Field name "+a+" not found."))},
c5(a){return v.getIsolateTag(a)},
fk(a){var t,s,r,q,p,o=$.db.$1(a),n=$.c4[o]
if(n!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:n,enumerable:false,writable:true,configurable:true})
return n.i}t=$.c9[o]
if(t!=null)return t
s=v.interceptorsByTag[o]
if(s==null){r=$.d7.$2(a,o)
if(r!=null){n=$.c4[r]
if(n!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:n,enumerable:false,writable:true,configurable:true})
return n.i}t=$.c9[r]
if(t!=null)return t
s=v.interceptorsByTag[r]
o=r}}if(s==null)return null
t=s.prototype
q=o[0]
if(q==="!"){n=A.cc(t)
$.c4[o]=n
Object.defineProperty(a,v.dispatchPropertyName,{value:n,enumerable:false,writable:true,configurable:true})
return n.i}if(q==="~"){$.c9[o]=t
return t}if(q==="-"){p=A.cc(t)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:p,enumerable:false,writable:true,configurable:true})
return p.i}if(q==="+")return A.de(a,t)
if(q==="*")throw A.a(A.cN(o))
if(v.leafTags[o]===true){p=A.cc(t)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:p,enumerable:false,writable:true,configurable:true})
return p.i}else return A.de(a,t)},
de(a,b){var t=Object.getPrototypeOf(a)
Object.defineProperty(t,v.dispatchPropertyName,{value:J.cr(b,t,null,null),enumerable:false,writable:true,configurable:true})
return b},
cc(a){return J.cr(a,!1,null,!!a.$iah)},
fm(a,b,c){var t=b.prototype
if(v.leafTags[a]===true)return A.cc(t)
else return J.cr(t,c,null,null)},
fg(){if(!0===$.cp)return
$.cp=!0
A.fh()},
fh(){var t,s,r,q,p,o,n,m
$.c4=Object.create(null)
$.c9=Object.create(null)
A.ff()
t=v.interceptorsByTag
s=Object.getOwnPropertyNames(t)
if(typeof window!="undefined"){window
r=function(){}
for(q=0;q<s.length;++q){p=s[q]
o=$.df.$1(p)
if(o!=null){n=A.fm(p,t[p],o)
if(n!=null){Object.defineProperty(o,v.dispatchPropertyName,{value:n,enumerable:false,writable:true,configurable:true})
r.prototype=o}}}}for(q=0;q<s.length;++q){p=s[q]
if(/^[A-Za-z_]/.test(p)){m=t[p]
t["!"+p]=m
t["~"+p]=m
t["-"+p]=m
t["+"+p]=m
t["*"+p]=m}}},
ff(){var t,s,r,q,p,o,n=B.y()
n=A.a6(B.z,A.a6(B.A,A.a6(B.i,A.a6(B.i,A.a6(B.B,A.a6(B.C,A.a6(B.D(B.h),n)))))))
if(typeof dartNativeDispatchHooksTransformer!="undefined"){t=dartNativeDispatchHooksTransformer
if(typeof t=="function")t=[t]
if(Array.isArray(t))for(s=0;s<t.length;++s){r=t[s]
if(typeof r=="function")n=r(n)||n}}q=n.getTag
p=n.getUnknownTag
o=n.prototypeForTag
$.db=new A.c6(q)
$.d7=new A.c7(p)
$.df=new A.c8(o)},
a6(a,b){return a(b)||b},
fa(a,b){var t=b.length,s=v.rttc[""+t+";"+a]
if(s==null)return null
if(t===0)return s
if(t===s.length)return s.apply(null,b)
return s(b)},
fn(a){if(/[[\]{}()*+?.\\^$|]/.test(a))return a.replace(/[[\]{}()*+?.\\^$|]/g,"\\$&")
return a},
aa:function aa(){},
ac:function ac(a,b){this.a=a
this.$ti=b},
au:function au(){},
bI:function bI(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
aq:function aq(){},
aX:function aX(a,b,c){this.a=a
this.b=b
this.c=c},
ba:function ba(a){this.a=a},
bu:function bu(a){this.a=a},
J:function J(){},
bn:function bn(){},
bo:function bo(){},
bH:function bH(){},
bG:function bG(){},
a9:function a9(a,b){this.a=a
this.b=b},
b7:function b7(a){this.a=a},
K:function K(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
bs:function bs(a,b){this.a=a
this.b=b
this.c=null},
L:function L(a,b){this.a=a
this.$ti=b},
b_:function b_(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
ak:function ak(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
c6:function c6(a){this.a=a},
c7:function c7(a){this.a=a},
c8:function c8(a){this.a=a},
eF(a){return a},
dP(a){return new Uint8Array(a)},
ap:function ap(){},
a0:function a0(){},
ao:function ao(){},
b1:function b1(){},
b2:function b2(){},
aA:function aA(){},
aB:function aB(){},
ch(a,b){var t=b.c
return t==null?b.c=A.aF(a,"cB",[b.x]):t},
cI(a){var t=a.w
if(t===6||t===7)return A.cI(a.x)
return t===11||t===12},
dT(a){return a.as},
aI(a){return A.c_(v.typeUniverse,a,!1)},
P(a0,a1,a2,a3){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=a1.w
switch(a){case 5:case 1:case 2:case 3:case 4:return a1
case 6:t=a1.x
s=A.P(a0,t,a2,a3)
if(s===t)return a1
return A.cW(a0,s,!0)
case 7:t=a1.x
s=A.P(a0,t,a2,a3)
if(s===t)return a1
return A.cV(a0,s,!0)
case 8:r=a1.y
q=A.a5(a0,r,a2,a3)
if(q===r)return a1
return A.aF(a0,a1.x,q)
case 9:p=a1.x
o=A.P(a0,p,a2,a3)
n=a1.y
m=A.a5(a0,n,a2,a3)
if(o===p&&m===n)return a1
return A.ci(a0,o,m)
case 10:l=a1.x
k=a1.y
j=A.a5(a0,k,a2,a3)
if(j===k)return a1
return A.cX(a0,l,j)
case 11:i=a1.x
h=A.P(a0,i,a2,a3)
g=a1.y
f=A.f3(a0,g,a2,a3)
if(h===i&&f===g)return a1
return A.cU(a0,h,f)
case 12:e=a1.y
a3+=e.length
d=A.a5(a0,e,a2,a3)
p=a1.x
o=A.P(a0,p,a2,a3)
if(d===e&&o===p)return a1
return A.cj(a0,o,d,!0)
case 13:c=a1.x
if(c<a3)return a1
b=a2[c-a3]
if(b==null)return a1
return b
default:throw A.a(A.aN("Attempted to substitute unexpected RTI kind "+a))}},
a5(a,b,c,d){var t,s,r,q,p=b.length,o=A.c1(p)
for(t=!1,s=0;s<p;++s){r=b[s]
q=A.P(a,r,c,d)
if(q!==r)t=!0
o[s]=q}return t?o:b},
f4(a,b,c,d){var t,s,r,q,p,o,n=b.length,m=A.c1(n)
for(t=!1,s=0;s<n;s+=3){r=b[s]
q=b[s+1]
p=b[s+2]
o=A.P(a,p,c,d)
if(o!==p)t=!0
m.splice(s,3,r,q,o)}return t?m:b},
f3(a,b,c,d){var t,s=b.a,r=A.a5(a,s,c,d),q=b.b,p=A.a5(a,q,c,d),o=b.c,n=A.f4(a,o,c,d)
if(r===s&&p===q&&n===o)return b
t=new A.bd()
t.a=r
t.b=p
t.c=n
return t},
k(a,b){a[v.arrayRti]=b
return a},
d8(a){var t=a.$S
if(t!=null){if(typeof t=="number")return A.fe(t)
return a.$S()}return null},
fi(a,b){var t
if(A.cI(b))if(a instanceof A.J){t=A.d8(a)
if(t!=null)return t}return A.aJ(a)},
aJ(a){if(a instanceof A.d)return A.a4(a)
if(Array.isArray(a))return A.ck(a)
return A.cl(J.S(a))},
ck(a){var t=a[v.arrayRti],s=u.b
if(t==null)return s
if(t.constructor!==s.constructor)return s
return t},
a4(a){var t=a.$ti
return t!=null?t:A.cl(a)},
cl(a){var t=a.constructor,s=t.$ccache
if(s!=null)return s
return A.eN(a,t)},
eN(a,b){var t=a instanceof A.J?Object.getPrototypeOf(Object.getPrototypeOf(a)).constructor:b,s=A.el(v.typeUniverse,t.name)
b.$ccache=s
return s},
fe(a){var t,s=v.types,r=s[a]
if(typeof r=="string"){t=A.c_(v.typeUniverse,r,!1)
s[a]=t
return t}return r},
fd(a){return A.R(A.a4(a))},
f2(a){var t=a instanceof A.J?A.d8(a):null
if(t!=null)return t
if(u.R.b(a))return J.dA(a).a
if(Array.isArray(a))return A.ck(a)
return A.aJ(a)},
R(a){var t=a.r
return t==null?a.r=new A.be(a):t},
dh(a){return A.R(A.c_(v.typeUniverse,a,!1))},
eM(a){var t=this
t.b=A.f1(t)
return t.b(a)},
f1(a){var t,s,r,q
if(a===u.K)return A.eU
if(A.T(a))return A.eY
t=a.w
if(t===6)return A.eK
if(t===1)return A.d5
if(t===7)return A.eO
s=A.f0(a)
if(s!=null)return s
if(t===8){r=a.x
if(a.y.every(A.T)){a.f="$i"+r
if(r==="x")return A.eS
if(a===u.m)return A.eR
return A.eX}}else if(t===10){q=A.fa(a.x,a.y)
return q==null?A.d5:q}return A.eI},
f0(a){if(a.w===8){if(a===u.S)return A.eP
if(a===u.i||a===u.H)return A.eT
if(a===u.N)return A.eW
if(a===u.y)return A.cm}return null},
eL(a){var t=this,s=A.eH
if(A.T(t))s=A.ez
else if(t===u.K)s=A.ex
else if(A.a7(t)){s=A.eJ
if(t===u.x)s=A.es
else if(t===u.w)s=A.ey
else if(t===u.u)s=A.eo
else if(t===u.D)s=A.ew
else if(t===u.I)s=A.eq
else if(t===u.B)s=A.eu}else if(t===u.S)s=A.er
else if(t===u.N)s=A.d0
else if(t===u.y)s=A.en
else if(t===u.H)s=A.ev
else if(t===u.i)s=A.ep
else if(t===u.m)s=A.et
t.a=s
return t.a(a)},
eI(a){var t=this
if(a==null)return A.a7(t)
return A.fj(v.typeUniverse,A.fi(a,t),t)},
eK(a){if(a==null)return!0
return this.x.b(a)},
eX(a){var t,s=this
if(a==null)return A.a7(s)
t=s.f
if(a instanceof A.d)return!!a[t]
return!!J.S(a)[t]},
eS(a){var t,s=this
if(a==null)return A.a7(s)
if(typeof a!="object")return!1
if(Array.isArray(a))return!0
t=s.f
if(a instanceof A.d)return!!a[t]
return!!J.S(a)[t]},
eR(a){var t=this
if(a==null)return!1
if(typeof a=="object"){if(a instanceof A.d)return!!a[t.f]
return!0}if(typeof a=="function")return!0
return!1},
d4(a){if(typeof a=="object"){if(a instanceof A.d)return u.m.b(a)
return!0}if(typeof a=="function")return!0
return!1},
eH(a){var t=this
if(a==null){if(A.a7(t))return a}else if(t.b(a))return a
throw A.m(A.d1(a,t),new Error())},
eJ(a){var t=this
if(a==null||t.b(a))return a
throw A.m(A.d1(a,t),new Error())},
d1(a,b){return new A.aD("TypeError: "+A.cP(a,A.q(b,null)))},
cP(a,b){return A.aR(a)+": type '"+A.q(A.f2(a),null)+"' is not a subtype of type '"+b+"'"},
r(a,b){return new A.aD("TypeError: "+A.cP(a,b))},
eO(a){var t=this
return t.x.b(a)||A.ch(v.typeUniverse,t).b(a)},
eU(a){return a!=null},
ex(a){if(a!=null)return a
throw A.m(A.r(a,"Object"),new Error())},
eY(a){return!0},
ez(a){return a},
d5(a){return!1},
cm(a){return!0===a||!1===a},
en(a){if(!0===a)return!0
if(!1===a)return!1
throw A.m(A.r(a,"bool"),new Error())},
eo(a){if(!0===a)return!0
if(!1===a)return!1
if(a==null)return a
throw A.m(A.r(a,"bool?"),new Error())},
ep(a){if(typeof a=="number")return a
throw A.m(A.r(a,"double"),new Error())},
eq(a){if(typeof a=="number")return a
if(a==null)return a
throw A.m(A.r(a,"double?"),new Error())},
eP(a){return typeof a=="number"&&Math.floor(a)===a},
er(a){if(typeof a=="number"&&Math.floor(a)===a)return a
throw A.m(A.r(a,"int"),new Error())},
es(a){if(typeof a=="number"&&Math.floor(a)===a)return a
if(a==null)return a
throw A.m(A.r(a,"int?"),new Error())},
eT(a){return typeof a=="number"},
ev(a){if(typeof a=="number")return a
throw A.m(A.r(a,"num"),new Error())},
ew(a){if(typeof a=="number")return a
if(a==null)return a
throw A.m(A.r(a,"num?"),new Error())},
eW(a){return typeof a=="string"},
d0(a){if(typeof a=="string")return a
throw A.m(A.r(a,"String"),new Error())},
ey(a){if(typeof a=="string")return a
if(a==null)return a
throw A.m(A.r(a,"String?"),new Error())},
et(a){if(A.d4(a))return a
throw A.m(A.r(a,"JSObject"),new Error())},
eu(a){if(a==null)return a
if(A.d4(a))return a
throw A.m(A.r(a,"JSObject?"),new Error())},
d6(a,b){var t,s,r
for(t="",s="",r=0;r<a.length;++r,s=", ")t+=s+A.q(a[r],b)
return t},
f_(a,b){var t,s,r,q,p,o,n=a.x,m=a.y
if(""===n)return"("+A.d6(m,b)+")"
t=m.length
s=n.split(",")
r=s.length-t
for(q="(",p="",o=0;o<t;++o,p=", "){q+=p
if(r===0)q+="{"
q+=A.q(m[o],b)
if(r>=0)q+=" "+s[r];++r}return q+"})"},
d2(a0,a1,a2){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=", ",a=null
if(a2!=null){t=a2.length
if(a1==null)a1=A.k([],u.s)
else a=a1.length
s=a1.length
for(r=t;r>0;--r)a1.push("T"+(s+r))
for(q=u.X,p="<",o="",r=0;r<t;++r,o=b){p=p+o+a1[a1.length-1-r]
n=a2[r]
m=n.w
if(!(m===2||m===3||m===4||m===5||n===q))p+=" extends "+A.q(n,a1)}p+=">"}else p=""
q=a0.x
l=a0.y
k=l.a
j=k.length
i=l.b
h=i.length
g=l.c
f=g.length
e=A.q(q,a1)
for(d="",c="",r=0;r<j;++r,c=b)d+=c+A.q(k[r],a1)
if(h>0){d+=c+"["
for(c="",r=0;r<h;++r,c=b)d+=c+A.q(i[r],a1)
d+="]"}if(f>0){d+=c+"{"
for(c="",r=0;r<f;r+=3,c=b){d+=c
if(g[r+1])d+="required "
d+=A.q(g[r+2],a1)+" "+g[r]}d+="}"}if(a!=null){a1.toString
a1.length=a}return p+"("+d+") => "+e},
q(a,b){var t,s,r,q,p,o,n=a.w
if(n===5)return"erased"
if(n===2)return"dynamic"
if(n===3)return"void"
if(n===1)return"Never"
if(n===4)return"any"
if(n===6){t=a.x
s=A.q(t,b)
r=t.w
return(r===11||r===12?"("+s+")":s)+"?"}if(n===7)return"FutureOr<"+A.q(a.x,b)+">"
if(n===8){q=A.f5(a.x)
p=a.y
return p.length>0?q+("<"+A.d6(p,b)+">"):q}if(n===10)return A.f_(a,b)
if(n===11)return A.d2(a,b,null)
if(n===12)return A.d2(a.x,b,a.y)
if(n===13){o=a.x
return b[b.length-1-o]}return"?"},
f5(a){var t=A.di(a)
if(t!=null)return t
return"minified:"+a},
em(a,b){var t=a.tR[b]
while(typeof t=="string")t=a.tR[t]
return t},
el(a,b){var t,s,r,q,p,o=a.eT,n=o[b]
if(n==null)return A.c_(a,b,!1)
else if(typeof n=="number"){t=n
s=A.aG(a,5,"#")
r=A.c1(t)
for(q=0;q<t;++q)r[q]=s
p=A.aF(a,b,r)
o[b]=p
return p}else return n},
ej(a,b){return A.cZ(a.tR,b)},
ei(a,b){return A.cZ(a.eT,b)},
c_(a,b,c){var t,s=a.eC,r=s.get(b)
if(r!=null)return r
t=A.cY(a,null,b,!1)
s.set(b,t)
return t},
c0(a,b,c){var t,s,r=b.z
if(r==null)r=b.z=new Map()
t=r.get(c)
if(t!=null)return t
s=A.cY(a,b,c,!0)
r.set(c,s)
return s},
ek(a,b,c){var t,s,r,q=b.Q
if(q==null)q=b.Q=new Map()
t=c.as
s=q.get(t)
if(s!=null)return s
r=A.ci(a,b,c.w===9?c.y:[c])
q.set(t,r)
return r},
cY(a,b,c,d){return A.ea(A.e4(a,b,c,d))},
H(a,b){b.a=A.eL
b.b=A.eM
return b},
aG(a,b,c){var t,s,r=a.eC.get(c)
if(r!=null)return r
t=new A.u(null,null)
t.w=b
t.as=c
s=A.H(a,t)
a.eC.set(c,s)
return s},
cW(a,b,c){var t,s=b.as+"?",r=a.eC.get(s)
if(r!=null)return r
t=A.eg(a,b,s,c)
a.eC.set(s,t)
return t},
eg(a,b,c,d){var t,s,r
if(d){t=b.w
s=!0
if(!A.T(b))if(!(b===u.P||b===u.T))if(t!==6)s=t===7&&A.a7(b.x)
if(s)return b
else if(t===1)return u.P}r=new A.u(null,null)
r.w=6
r.x=b
r.as=c
return A.H(a,r)},
cV(a,b,c){var t,s=b.as+"/",r=a.eC.get(s)
if(r!=null)return r
t=A.ee(a,b,s,c)
a.eC.set(s,t)
return t},
ee(a,b,c,d){var t,s
if(d){t=b.w
if(A.T(b)||b===u.K)return b
else if(t===1)return A.aF(a,"cB",[b])
else if(b===u.P||b===u.T)return u.U}s=new A.u(null,null)
s.w=7
s.x=b
s.as=c
return A.H(a,s)},
eh(a,b){var t,s,r=""+b+"^",q=a.eC.get(r)
if(q!=null)return q
t=new A.u(null,null)
t.w=13
t.x=b
t.as=r
s=A.H(a,t)
a.eC.set(r,s)
return s},
aE(a){var t,s,r,q=a.length
for(t="",s="",r=0;r<q;++r,s=",")t+=s+a[r].as
return t},
ed(a){var t,s,r,q,p,o=a.length
for(t="",s="",r=0;r<o;r+=3,s=","){q=a[r]
p=a[r+1]?"!":":"
t+=s+q+p+a[r+2].as}return t},
aF(a,b,c){var t,s,r,q=b
if(c.length>0)q+="<"+A.aE(c)+">"
t=a.eC.get(q)
if(t!=null)return t
s=new A.u(null,null)
s.w=8
s.x=b
s.y=c
if(c.length>0)s.c=c[0]
s.as=q
r=A.H(a,s)
a.eC.set(q,r)
return r},
ci(a,b,c){var t,s,r,q,p,o
if(b.w===9){t=b.x
s=b.y.concat(c)}else{s=c
t=b}r=t.as+(";<"+A.aE(s)+">")
q=a.eC.get(r)
if(q!=null)return q
p=new A.u(null,null)
p.w=9
p.x=t
p.y=s
p.as=r
o=A.H(a,p)
a.eC.set(r,o)
return o},
cX(a,b,c){var t,s,r="+"+(b+"("+A.aE(c)+")"),q=a.eC.get(r)
if(q!=null)return q
t=new A.u(null,null)
t.w=10
t.x=b
t.y=c
t.as=r
s=A.H(a,t)
a.eC.set(r,s)
return s},
cU(a,b,c){var t,s,r,q,p,o=b.as,n=c.a,m=n.length,l=c.b,k=l.length,j=c.c,i=j.length,h="("+A.aE(n)
if(k>0){t=m>0?",":""
h+=t+"["+A.aE(l)+"]"}if(i>0){t=m>0?",":""
h+=t+"{"+A.ed(j)+"}"}s=o+(h+")")
r=a.eC.get(s)
if(r!=null)return r
q=new A.u(null,null)
q.w=11
q.x=b
q.y=c
q.as=s
p=A.H(a,q)
a.eC.set(s,p)
return p},
cj(a,b,c,d){var t,s=b.as+("<"+A.aE(c)+">"),r=a.eC.get(s)
if(r!=null)return r
t=A.ef(a,b,c,s,d)
a.eC.set(s,t)
return t},
ef(a,b,c,d,e){var t,s,r,q,p,o,n,m
if(e){t=c.length
s=A.c1(t)
for(r=0,q=0;q<t;++q){p=c[q]
if(p.w===1){s[q]=p;++r}}if(r>0){o=A.P(a,b,s,0)
n=A.a5(a,c,s,0)
return A.cj(a,o,n,c!==n)}}m=new A.u(null,null)
m.w=12
m.x=b
m.y=c
m.as=d
return A.H(a,m)},
e4(a,b,c,d){return{u:a,e:b,r:c,s:[],p:0,n:d}},
ea(a){var t,s,r,q,p,o,n,m=a.r,l=a.s
for(t=m.length,s=0;s<t;){r=m.charCodeAt(s)
if(r>=48&&r<=57)s=A.e6(s+1,r,m,l)
else if((((r|32)>>>0)-97&65535)<26||r===95||r===36||r===124)s=A.cR(a,s,m,l,!1)
else if(r===46)s=A.cR(a,s,m,l,!0)
else{++s
switch(r){case 44:break
case 58:l.push(!1)
break
case 33:l.push(!0)
break
case 59:l.push(A.O(a.u,a.e,l.pop()))
break
case 94:l.push(A.eh(a.u,l.pop()))
break
case 35:l.push(A.aG(a.u,5,"#"))
break
case 64:l.push(A.aG(a.u,2,"@"))
break
case 126:l.push(A.aG(a.u,3,"~"))
break
case 60:l.push(a.p)
a.p=l.length
break
case 62:A.e8(a,l)
break
case 38:A.e7(a,l)
break
case 63:q=a.u
l.push(A.cW(q,A.O(q,a.e,l.pop()),a.n))
break
case 47:q=a.u
l.push(A.cV(q,A.O(q,a.e,l.pop()),a.n))
break
case 40:l.push(-3)
l.push(a.p)
a.p=l.length
break
case 41:A.e5(a,l)
break
case 91:l.push(a.p)
a.p=l.length
break
case 93:p=l.splice(a.p)
A.cS(a.u,a.e,p)
a.p=l.pop()
l.push(p)
l.push(-1)
break
case 123:l.push(a.p)
a.p=l.length
break
case 125:p=l.splice(a.p)
A.eb(a.u,a.e,p)
a.p=l.pop()
l.push(p)
l.push(-2)
break
case 43:o=m.indexOf("(",s)
l.push(m.substring(s,o))
l.push(-4)
l.push(a.p)
a.p=l.length
s=o+1
break
default:throw"Bad character "+r}}}n=l.pop()
return A.O(a.u,a.e,n)},
e6(a,b,c,d){var t,s,r=b-48
for(t=c.length;a<t;++a){s=c.charCodeAt(a)
if(!(s>=48&&s<=57))break
r=r*10+(s-48)}d.push(r)
return a},
cR(a,b,c,d,e){var t,s,r,q,p,o,n=b+1
for(t=c.length;n<t;++n){s=c.charCodeAt(n)
if(s===46){if(e)break
e=!0}else{if(!((((s|32)>>>0)-97&65535)<26||s===95||s===36||s===124))r=s>=48&&s<=57
else r=!0
if(!r)break}}q=c.substring(b,n)
if(e){t=a.u
p=a.e
if(p.w===9)p=p.x
o=A.em(t,p.x)[q]
if(o==null)A.a8('No "'+q+'" in "'+A.dT(p)+'"')
d.push(A.c0(t,p,o))}else d.push(q)
return n},
e8(a,b){var t,s=a.u,r=A.cQ(a,b),q=b.pop()
if(typeof q=="string")b.push(A.aF(s,q,r))
else{t=A.O(s,a.e,q)
switch(t.w){case 11:b.push(A.cj(s,t,r,a.n))
break
default:b.push(A.ci(s,t,r))
break}}},
e5(a,b){var t,s,r,q=a.u,p=b.pop(),o=null,n=null
if(typeof p=="number")switch(p){case-1:o=b.pop()
break
case-2:n=b.pop()
break
default:b.push(p)
break}else b.push(p)
t=A.cQ(a,b)
p=b.pop()
switch(p){case-3:p=b.pop()
if(o==null)o=q.sEA
if(n==null)n=q.sEA
s=A.O(q,a.e,p)
r=new A.bd()
r.a=t
r.b=o
r.c=n
b.push(A.cU(q,s,r))
return
case-4:b.push(A.cX(q,b.pop(),t))
return
default:throw A.a(A.aN("Unexpected state under `()`: "+A.f(p)))}},
e7(a,b){var t=b.pop()
if(0===t){b.push(A.aG(a.u,1,"0&"))
return}if(1===t){b.push(A.aG(a.u,4,"1&"))
return}throw A.a(A.aN("Unexpected extended operation "+A.f(t)))},
cQ(a,b){var t=b.splice(a.p)
A.cS(a.u,a.e,t)
a.p=b.pop()
return t},
O(a,b,c){if(typeof c=="string")return A.aF(a,c,a.sEA)
else if(typeof c=="number"){b.toString
return A.e9(a,b,c)}else return c},
cS(a,b,c){var t,s=c.length
for(t=0;t<s;++t)c[t]=A.O(a,b,c[t])},
eb(a,b,c){var t,s=c.length
for(t=2;t<s;t+=3)c[t]=A.O(a,b,c[t])},
e9(a,b,c){var t,s,r=b.w
if(r===9){if(c===0)return b.x
t=b.y
s=t.length
if(c<=s)return t[c-1]
c-=s
b=b.x
r=b.w}else if(c===0)return b
if(r!==8)throw A.a(A.aN("Indexed base must be an interface type"))
t=b.y
if(c<=t.length)return t[c-1]
throw A.a(A.aN("Bad index "+c+" for "+b.h(0)))},
fj(a,b,c){var t,s=b.d
if(s==null)s=b.d=new Map()
t=s.get(c)
if(t==null){t=A.j(a,b,null,c,null)
s.set(c,t)}return t},
j(a,b,c,d,e){var t,s,r,q,p,o,n,m,l,k,j
if(b===d)return!0
if(A.T(d))return!0
t=b.w
if(t===4)return!0
if(A.T(b))return!1
if(b.w===1)return!0
s=t===13
if(s)if(A.j(a,c[b.x],c,d,e))return!0
r=d.w
q=u.P
if(b===q||b===u.T){if(r===7)return A.j(a,b,c,d.x,e)
return d===q||d===u.T||r===6}if(d===u.K){if(t===7)return A.j(a,b.x,c,d,e)
return t!==6}if(t===7){if(!A.j(a,b.x,c,d,e))return!1
return A.j(a,A.ch(a,b),c,d,e)}if(t===6)return A.j(a,q,c,d,e)&&A.j(a,b.x,c,d,e)
if(r===7){if(A.j(a,b,c,d.x,e))return!0
return A.j(a,b,c,A.ch(a,d),e)}if(r===6)return A.j(a,b,c,q,e)||A.j(a,b,c,d.x,e)
if(s)return!1
q=t!==11
if((!q||t===12)&&d===u.Z)return!0
p=t===10
if(p&&d===u.L)return!0
if(r===12){if(b===u.g)return!0
if(t!==12)return!1
o=b.y
n=d.y
m=o.length
if(m!==n.length)return!1
c=c==null?o:o.concat(c)
e=e==null?n:n.concat(e)
for(l=0;l<m;++l){k=o[l]
j=n[l]
if(!A.j(a,k,c,j,e)||!A.j(a,j,e,k,c))return!1}return A.d3(a,b.x,c,d.x,e)}if(r===11){if(b===u.g)return!0
if(q)return!1
return A.d3(a,b,c,d,e)}if(t===8){if(r!==8)return!1
return A.eQ(a,b,c,d,e)}if(p&&r===10)return A.eV(a,b,c,d,e)
return!1},
d3(a2,a3,a4,a5,a6){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1
if(!A.j(a2,a3.x,a4,a5.x,a6))return!1
t=a3.y
s=a5.y
r=t.a
q=s.a
p=r.length
o=q.length
if(p>o)return!1
n=o-p
m=t.b
l=s.b
k=m.length
j=l.length
if(p+k<o+j)return!1
for(i=0;i<p;++i){h=r[i]
if(!A.j(a2,q[i],a6,h,a4))return!1}for(i=0;i<n;++i){h=m[i]
if(!A.j(a2,q[p+i],a6,h,a4))return!1}for(i=0;i<j;++i){h=m[n+i]
if(!A.j(a2,l[i],a6,h,a4))return!1}g=t.c
f=s.c
e=g.length
d=f.length
for(c=0,b=0;b<d;b+=3){a=f[b]
for(;;){if(c>=e)return!1
a0=g[c]
c+=3
if(a<a0)return!1
a1=g[c-2]
if(a0<a){if(a1)return!1
continue}h=f[b+1]
if(a1&&!h)return!1
h=g[c-1]
if(!A.j(a2,f[b+2],a6,h,a4))return!1
break}}while(c<e){if(g[c+1])return!1
c+=3}return!0},
eQ(a,b,c,d,e){var t,s,r,q,p,o=b.x,n=d.x
while(o!==n){t=a.tR[o]
if(t==null)return!1
if(typeof t=="string"){o=t
continue}s=t[n]
if(s==null)return!1
r=s.length
q=r>0?new Array(r):v.typeUniverse.sEA
for(p=0;p<r;++p)q[p]=A.c0(a,b,s[p])
return A.d_(a,q,null,c,d.y,e)}return A.d_(a,b.y,null,c,d.y,e)},
d_(a,b,c,d,e,f){var t,s=b.length
for(t=0;t<s;++t)if(!A.j(a,b[t],d,e[t],f))return!1
return!0},
eV(a,b,c,d,e){var t,s=b.y,r=d.y,q=s.length
if(q!==r.length)return!1
if(b.x!==d.x)return!1
for(t=0;t<q;++t)if(!A.j(a,s[t],c,r[t],e))return!1
return!0},
a7(a){var t=a.w,s=!0
if(!(a===u.P||a===u.T))if(!A.T(a))if(t!==6)s=t===7&&A.a7(a.x)
return s},
T(a){var t=a.w
return t===2||t===3||t===4||t===5||a===u.X},
cZ(a,b){var t,s,r=Object.keys(b),q=r.length
for(t=0;t<q;++t){s=r[t]
a[s]=b[s]}},
c1(a){return a>0?new Array(a):v.typeUniverse.sEA},
u:function u(a,b){var _=this
_.a=a
_.b=b
_.r=_.f=_.d=_.c=null
_.w=0
_.as=_.Q=_.z=_.y=_.x=null},
bd:function bd(){this.c=this.b=this.a=null},
be:function be(a){this.a=a},
bc:function bc(){},
aD:function aD(a){this.a=a},
cT(a,b,c){return 0},
aC:function aC(a){var _=this
_.a=a
_.e=_.d=_.c=_.b=null},
a3:function a3(a,b){this.a=a
this.$ti=b},
am(a,b,c){return A.d9(a,new A.K(b.l("@<0>").aJ(c).l("K<1,2>")))},
cg(a){var t,s
if(A.cq(a))return"{...}"
t=new A.ax("")
try{s={}
$.Q.push(a)
t.a+="{"
s.a=!0
a.t(0,new A.bt(s,t))
t.a+="}"}finally{$.Q.pop()}s=t.a
return s.charCodeAt(0)==0?s:s},
z:function z(){},
A:function A(){},
bt:function bt(a,b){this.a=a
this.b=b},
e1(a,b,c,d,e,f,g,h){var t,s,r,q,p,o,n=h>>>2,m=3-(h&3)
for(t=f.$flags|0,s=c,r=0;s<d;++s){q=b[s]
r=(r|q)>>>0
n=(n<<8|q)&16777215;--m
if(m===0){p=g+1
t&2&&A.I(f)
f[g]=a.charCodeAt(n>>>18&63)
g=p+1
f[p]=a.charCodeAt(n>>>12&63)
p=g+1
f[g]=a.charCodeAt(n>>>6&63)
g=p+1
f[p]=a.charCodeAt(n&63)
n=0
m=3}}if(r>=0&&r<=255){if(m<3){p=g+1
o=p+1
if(3-m===1){t&2&&A.I(f)
f[g]=a.charCodeAt(n>>>2&63)
f[p]=a.charCodeAt(n<<4&63)
f[o]=61
f[o+1]=61}else{t&2&&A.I(f)
f[g]=a.charCodeAt(n>>>10&63)
f[p]=a.charCodeAt(n>>>4&63)
f[o]=a.charCodeAt(n<<2&63)
f[o+1]=61}return 0}return(n<<2|3-m)>>>0}for(s=c;s<d;){q=b[s]
if(q<0||q>255)break;++s}throw A.a(A.cv(b,"Not a byte value at index "+s+": 0x"+B.c.b7(b[s],16),null))},
e0(a,b,c,d,e,f){var t,s,r,q,p,o,n,m="Invalid encoding before padding",l="Invalid character",k=B.c.B(f,2),j=f&3,i=$.dx()
for(t=d.$flags|0,s=b,r=0;s<c;++s){q=a.charCodeAt(s)
r|=q
p=i[q&127]
if(p>=0){k=(k<<6|p)&16777215
j=j+1&3
if(j===0){o=e+1
t&2&&A.I(d)
d[e]=k>>>16&255
e=o+1
d[o]=k>>>8&255
o=e+1
d[e]=k&255
e=o
k=0}continue}else if(p===-1&&j>1){if(r>127)break
if(j===3){if((k&3)!==0)throw A.a(A.X(m,a,s))
t&2&&A.I(d)
d[e]=k>>>10
d[e+1]=k>>>2}else{if((k&15)!==0)throw A.a(A.X(m,a,s))
t&2&&A.I(d)
d[e]=k>>>4}n=(3-j)*3
if(q===37)n+=2
return A.cO(a,s+1,c,-n-1)}throw A.a(A.X(l,a,s))}if(r>=0&&r<=127)return(k<<2|j)>>>0
for(s=b;s<c;++s)if(a.charCodeAt(s)>127)break
throw A.a(A.X(l,a,s))},
dZ(a,b,c,d){var t=A.e_(a,b,c),s=(d&3)+(t-b),r=B.c.B(s,2)*3,q=s&3
if(q!==0&&t<c)r+=q-1
if(r>0)return new Uint8Array(r)
return $.dw()},
e_(a,b,c){var t,s=c,r=s,q=0
for(;;){if(!(r>b&&q<2))break
A:{--r
t=a.charCodeAt(r)
if(t===61){++q
s=r
break A}if((t|32)===100){if(r===b)break;--r
t=a.charCodeAt(r)}if(t===51){if(r===b)break;--r
t=a.charCodeAt(r)}if(t===37){++q
s=r
break A}break}}return s},
cO(a,b,c,d){var t,s
if(b===c)return d
t=-d-1
while(t>0){s=a.charCodeAt(b)
if(t===3){if(s===61){t-=3;++b
break}if(s===37){--t;++b
if(b===c)break
s=a.charCodeAt(b)}else break}if((t>3?t-3:t)===2){if(s!==51)break;++b;--t
if(b===c)break
s=a.charCodeAt(b)}if((s|32)!==100)break;++b;--t
if(b===c)break}if(b!==c)throw A.a(A.X("Invalid padding character",a,b))
return-t-1},
cD(a,b,c){return new A.al(a,b)},
eD(a){return a.a5()},
e2(a,b){return new A.bO(a,[],A.f9())},
e3(a,b,c){var t,s=new A.ax(""),r=A.e2(s,b)
r.N(a)
t=s.a
return t.charCodeAt(0)==0?t:t},
bk:function bk(){},
bm:function bm(){},
bL:function bL(a){this.a=0
this.b=a},
bl:function bl(){},
bK:function bK(){this.a=0},
aO:function aO(){},
aQ:function aQ(){},
al:function al(a,b){this.a=a
this.b=b},
aY:function aY(a,b){this.a=a
this.b=b},
bq:function bq(){},
br:function br(a){this.b=a},
bP:function bP(){},
bQ:function bQ(a,b){this.a=a
this.b=b},
bO:function bO(a,b,c){this.c=a
this.a=b
this.b=c},
dO(a,b,c){var t,s
if(a>4294967295)A.a8(A.at(a,0,4294967295,"length",null))
t=A.k(new Array(a),c.l("h<0>"))
t.$flags=1
s=t
return s},
dW(a){var t
A.cG(0,"start")
t=A.dX(a,0,null)
return t},
dX(a,b,c){var t=a.length
if(b>=t)return""
return A.dR(a,b,t)},
cL(a,b,c){var t=J.cu(b)
if(!t.i())return a
if(c.length===0){do a+=A.f(t.gj())
while(t.i())}else{a+=A.f(t.gj())
while(t.i())a=a+c+A.f(t.gj())}return a},
dJ(a,b){var t,s
for(t=0;t<3;++t){s=a[t]
if(s.b===b)return s}throw A.a(A.cv(b,"name","No enum value with that name"))},
aR(a){if(typeof a=="number"||A.cm(a)||a==null)return J.aK(a)
if(typeof a=="string")return JSON.stringify(a)
return A.dQ(a)},
aN(a){return new A.aM(a)},
bj(a){return new A.D(!1,null,null,a)},
cv(a,b,c){return new A.D(!0,a,b,c)},
dS(a,b){return new A.as(null,null,!0,a,b,"Value not in range")},
at(a,b,c,d,e){return new A.as(b,c,!0,a,d,"Invalid value")},
cH(a,b,c){if(0>a||a>c)throw A.a(A.at(a,0,c,"start",null))
if(b!=null){if(a>b||b>c)throw A.a(A.at(b,a,c,"end",null))
return b}return c},
cG(a,b){if(a<0)throw A.a(A.at(a,0,null,b,null))
return a},
dK(a,b,c,d){return new A.aT(b,!0,a,d,"Index out of range")},
bb(a){return new A.az(a)},
cN(a){return new A.b9(a)},
dV(a){return new A.aw(a)},
V(a){return new A.aP(a)},
X(a,b,c){return new A.W(a,b,c)},
dN(a,b,c){var t,s
if(A.cq(a)){if(b==="("&&c===")")return"(...)"
return b+"..."+c}t=A.k([],u.s)
$.Q.push(a)
try{A.eZ(a,t)}finally{$.Q.pop()}s=A.cL(b,t,", ")+c
return s.charCodeAt(0)==0?s:s},
cC(a,b,c){var t,s
if(A.cq(a))return b+"..."+c
t=new A.ax(b)
$.Q.push(a)
try{s=t
s.a=A.cL(s.a,a,", ")}finally{$.Q.pop()}t.a+=c
s=t.a
return s.charCodeAt(0)==0?s:s},
eZ(a,b){var t,s,r,q,p,o,n,m=a.gp(a),l=0,k=0
for(;;){if(!(l<80||k<3))break
if(!m.i())return
t=A.f(m.gj())
b.push(t)
l+=t.length+2;++k}if(!m.i()){if(k<=5)return
s=b.pop()
r=b.pop()}else{q=m.gj();++k
if(!m.i()){if(k<=4){b.push(A.f(q))
return}s=A.f(q)
r=b.pop()
l+=s.length+2}else{p=m.gj();++k
for(;m.i();q=p,p=o){o=m.gj();++k
if(k>100){for(;;){if(!(l>75&&k>3))break
l-=b.pop().length+2;--k}b.push("...")
return}}r=A.f(q)
s=A.f(p)
l+=s.length+r.length+4}}if(k>b.length+2){l+=5
n="..."}else n=null
for(;;){if(!(l>80&&b.length>3))break
l-=b.pop().length+2
if(n==null){l+=5
n="..."}}if(n!=null)b.push(n)
b.push(r)
b.push(s)},
bM:function bM(){},
c:function c(){},
aM:function aM(a){this.a=a},
ay:function ay(){},
D:function D(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
as:function as(a,b,c,d,e,f){var _=this
_.e=a
_.f=b
_.a=c
_.b=d
_.c=e
_.d=f},
aT:function aT(a,b,c,d,e){var _=this
_.f=a
_.a=b
_.b=c
_.c=d
_.d=e},
az:function az(a){this.a=a},
b9:function b9(a){this.a=a},
aw:function aw(a){this.a=a},
aP:function aP(a){this.a=a},
b3:function b3(){},
av:function av(){},
W:function W(a,b,c){this.a=a
this.b=b
this.c=c},
Y:function Y(){},
an:function an(a,b,c){this.a=a
this.b=b
this.$ti=c},
N:function N(){},
d:function d(){},
ax:function ax(a){this.a=a},
cJ(a,b){var t=A.k([],u.n),s=A.k([],u.c),r=A.k([],u.J),q=A.k([],u.q),p=A.k([],u.t),o=a===B.u?1500:1/0,n=a===B.t?15:20
p=new A.b8(a,b,o,n,t,s,r,q,b>>>0,p)
p.aF(a,b)
return p},
cK(a,b){return(a&65535)*b+(((a>>>16)*b&65535)<<16>>>0)>>>0},
dU(a){var t,s,r,q,p,o,n,m,l=B.w.Z(a),k=l.length
if(k<6||l[0]!==1||l[1]>=3)throw A.a(B.G)
for(t=0,s=0;s<4;++s)t+=l[2+s]*B.c.ah(1,8*s)
r=A.cJ(B.p[l[1]],t)
q=new A.bF(r)
for(s=6;s<k;++s){for(p=0,o=0;;o+=7,s=n){n=s+1
m=l[s]
p+=B.c.ah(m&127,o)
if(m<128){s=n
break}if(o>14||n>=k)throw A.a(B.k)}if(s>=k||l[s]>205)throw A.a(B.k)
q.$1(p)
r.A(l[s])}q.$1(216001)
return r},
bh(a,b,c){return b+(a-b)*A.eG(-c*0.008333333333333333)},
eG(a){var t,s,r
for(t=1,s=1,r=1;r<12;++r){t*=a/r
s+=t}return s},
bg(a){var t,s,r,q
a-=Math.floor(a/6.283185307179586+0.5)*2*3.141592653589793
if(Math.abs(a)>1.5707963267948966)a=(a>0?3.141592653589793:-3.141592653589793)-a
for(t=-a*a,s=a,r=s,q=2;q<20;q+=2){r*=t/(q*(q+1))
s+=r}return s},
a1:function a1(a,b){this.a=a
this.b=b},
b6:function b6(a,b){this.a=a
this.b=b},
t:function t(a,b,c,d,e){var _=this
_.c=a
_.d=b
_.e=c
_.a=d
_.b=e},
w:function w(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.w=_.r=!1},
B:function B(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
y:function y(a,b){this.a=a
this.b=b},
o:function o(a,b,c){this.a=a
this.b=b
this.c=c},
bv:function bv(a,b,c,d,e,f,g,h,i,j,k){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k},
b8:function b8(a,b,c,d,e,f,g,h,i,j){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.z=_.y=_.x=_.w=_.r=_.f=_.e=0
_.Q=2.4
_.as=50
_.ax=_.at=0
_.ay=1
_.id=_.go=_.fy=_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=_.ch=0
_.k1=!0
_.k2=!1
_.k3=null
_.k4=e
_.ok=f
_.p1=g
_.p2=h
_.p3=null
_.p4=0
_.R8=!1
_.x2=_.x1=_.to=_.ry=_.rx=_.RG=0
_.xr=i
_.y1=60
_.aq=_.y2=0
_.a0=j
_.ar=0},
bD:function bD(a){this.a=a},
bE:function bE(a){this.a=a},
bB:function bB(a,b){this.a=a
this.b=b},
bA:function bA(a){this.a=a},
bC:function bC(a,b){this.a=a
this.b=b},
bw:function bw(a,b){this.a=a
this.b=b},
bx:function bx(){},
by:function by(){},
bz:function bz(){},
bF:function bF(a){this.a=a},
fl(){var t,s,r={}
r.version=1
t=new A.ca()
if(typeof t=="function")A.a8(A.bj("Attempting to rewrap a JS function."))
s=function(a,b){return function(c,d){return a(b,c,d,arguments.length)}}(A.eC,t)
s[$.bi()]=t
r.start=s
r.check=A.aH(new A.cb())
v.G.ShakeWell=r},
bf(a){var t={}
a.t(0,new A.c3(t))
return t},
ec(a){var t=new A.bR(a,{},A.k([],u.O))
t.aG(a)
return t},
ca:function ca(){},
cb:function cb(){},
G:function G(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.$ti=e},
c3:function c3(a){this.a=a},
bR:function bR(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.f=_.e=_.d=$},
bV:function bV(a){this.a=a},
bW:function bW(a){this.a=a},
bX:function bX(a){this.a=a},
bY:function bY(a){this.a=a},
bZ:function bZ(a){this.a=a},
bT:function bT(){},
bU:function bU(){},
bS:function bS(){},
di(a){return v.mangledGlobalNames[a]},
fo(a){throw A.m(A.cE(a),new Error())},
cs(){throw A.m(A.cE(""),new Error())},
c2(a){var t
if(typeof a=="function")throw A.a(A.bj("Attempting to rewrap a JS function."))
t=function(b,c){return function(){return b(c)}}(A.eA,a)
t[$.bi()]=a
return t},
aH(a){var t
if(typeof a=="function")throw A.a(A.bj("Attempting to rewrap a JS function."))
t=function(b,c){return function(d){return b(c,d,arguments.length)}}(A.eB,a)
t[$.bi()]=a
return t},
eA(a){return a.$0()},
eB(a,b,c){if(c>=1)return a.$1(b)
return a.$0()},
eC(a,b,c,d){if(d>=2)return a.$2(b,c)
if(d===1)return a.$1(b)
return a.$0()}},B={}
var w=[A,J,B]
var $={}
A.ce.prototype={}
J.aU.prototype={
H(a,b){return a===b},
gk(a){return A.ar(a)},
h(a){return"Instance of '"+A.b5(a)+"'"},
gq(a){return A.R(A.cl(this))}}
J.aW.prototype={
h(a){return String(a)},
gk(a){return a?519018:218159},
gq(a){return A.R(u.y)},
$ip:1,
$iv:1}
J.ad.prototype={
H(a,b){return null==b},
h(a){return"null"},
gk(a){return 0},
$ip:1}
J.ai.prototype={$ii:1}
J.F.prototype={
gk(a){return 0},
h(a){return String(a)}}
J.b4.prototype={}
J.a2.prototype={}
J.E.prototype={
h(a){var t=a[$.dk()]
if(t==null)t=a[$.bi()]
if(t==null)return this.aE(a)
return"JavaScript function for "+J.aK(t)}}
J.ag.prototype={
gk(a){return 0},
h(a){return String(a)}}
J.aj.prototype={
gk(a){return 0},
h(a){return String(a)}}
J.h.prototype={
F(a,b){var t
a.$flags&1&&A.I(a,"removeAt",1)
t=a.length
if(b>=t)throw A.a(A.dS(b,null))
return a.splice(b,1)[0]},
aV(a,b){a.$flags&1&&A.I(a,"addAll",2)
this.aH(a,b)
return},
aH(a,b){var t,s=b.length
if(s===0)return
if(a===b)throw A.a(A.V(a))
for(t=0;t<s;++t)a.push(b[t])},
am(a){a.$flags&1&&A.I(a,"clear","clear")
a.length=0},
t(a,b){var t,s=a.length
for(t=0;t<s;++t){b.$1(a[t])
if(a.length!==s)throw A.a(A.V(a))}},
gC(a){if(a.length>0)return a[0]
throw A.a(A.dM())},
aj(a,b){var t,s=a.length
for(t=0;t<s;++t){if(b.$1(a[t]))return!0
if(a.length!==s)throw A.a(A.V(a))}return!1},
gav(a){return a.length!==0},
h(a){return A.cC(a,"[","]")},
gp(a){return new J.aL(a,a.length,A.ck(a).l("aL<1>"))},
gk(a){return A.ar(a)},
$ix:1}
J.aV.prototype={
b8(a){var t,s,r
if(!Array.isArray(a))return null
t=a.$flags|0
if((t&4)!==0)s="const, "
else if((t&2)!==0)s="unmodifiable, "
else s=(t&1)!==0?"fixed, ":""
r="Instance of '"+A.b5(a)+"'"
if(s==="")return r
return r+" ("+s+"length: "+a.length+")"}}
J.bp.prototype={}
J.aL.prototype={
gj(){var t=this.d
return t==null?this.$ti.c.a(t):t},
i(){var t,s=this,r=s.a,q=r.length
if(s.b!==q)throw A.a(A.dg(r))
t=s.c
if(t>=q){s.d=null
return!1}s.d=r[t]
s.c=t+1
return!0}}
J.af.prototype={
Y(a,b){var t
if(a<b)return-1
else if(a>b)return 1
else if(a===b){if(a===0){t=this.ga4(b)
if(this.ga4(a)===t)return 0
if(this.ga4(a))return-1
return 1}return 0}else if(isNaN(a)){if(isNaN(b))return 0
return 1}else return-1},
ga4(a){return a===0?1/a<0:a<0},
ga7(a){var t
if(a>0)t=1
else t=a<0?-1:a
return t},
ak(a){var t,s
if(a>=0){if(a<=2147483647){t=a|0
return a===t?t:t+1}}else if(a>=-2147483648)return a|0
s=Math.ceil(a)
if(isFinite(s))return s
throw A.a(A.bb(""+a+".ceil()"))},
au(a){var t,s
if(a>=0){if(a<=2147483647)return a|0}else if(a>=-2147483648){t=a|0
return a===t?t:t-1}s=Math.floor(a)
if(isFinite(s))return s
throw A.a(A.bb(""+a+".floor()"))},
G(a){if(a>0){if(a!==1/0)return Math.round(a)}else if(a>-1/0)return 0-Math.round(0-a)
throw A.a(A.bb(""+a+".round()"))},
al(a,b,c){if(this.Y(b,c)>0)throw A.a(A.f7(b))
if(this.Y(a,b)<0)return b
if(this.Y(a,c)>0)return c
return a},
b7(a,b){var t,s,r,q
if(b<2||b>36)throw A.a(A.at(b,2,36,"radix",null))
t=a.toString(b)
if(t.charCodeAt(t.length-1)!==41)return t
s=/^([\da-z]+)(?:\.([\da-z]+))?\(e\+(\d+)\)$/.exec(t)
if(s==null)A.a8(A.bb("Unexpected toString result: "+t))
t=s[1]
r=+s[3]
q=s[2]
if(q!=null){t+=q
r-=q.length}return t+B.d.a6("0",r)},
h(a){if(a===0&&1/a<0)return"-0.0"
else return""+a},
gk(a){var t,s,r,q,p=a|0
if(a===p)return p&536870911
t=Math.abs(a)
s=Math.log(t)/0.6931471805599453|0
r=Math.pow(2,s)
q=t<1?t/r:r/t
return((q*9007199254740992|0)+(q*3542243181176521|0))*599197+s*1259&536870911},
aT(a,b){return(a|0)===a?a/b|0:this.aU(a,b)},
aU(a,b){var t=a/b
if(t>=-2147483648&&t<=2147483647)return t|0
if(t>0){if(t!==1/0)return Math.floor(t)}else if(t>-1/0)return Math.ceil(t)
throw A.a(A.bb("Result of truncating division is "+A.f(t)+": "+A.f(a)+" ~/ "+b))},
ah(a,b){return b>31?0:a<<b>>>0},
B(a,b){var t
if(a>0)t=this.aS(a,b)
else{t=b>31?31:b
t=a>>t>>>0}return t},
aS(a,b){return b>31?0:a>>>b},
gq(a){return A.R(u.H)},
$ib:1}
J.Z.prototype={
ga7(a){var t
if(a>0)t=1
else t=a<0?-1:a
return t},
gq(a){return A.R(u.S)},
$ip:1,
$ie:1}
J.ae.prototype={
gq(a){return A.R(u.i)},
$ip:1}
J.a_.prototype={
v(a,b,c){return a.substring(b,A.cH(b,c,a.length))},
a6(a,b){var t,s
if(0>=b)return""
if(b===1||a.length===0)return a
if(b!==b>>>0)throw A.a(B.E)
for(t=a,s="";;){if((b&1)===1)s=t+s
b=b>>>1
if(b===0)break
t+=t}return s},
h(a){return a},
gk(a){var t,s,r
for(t=a.length,s=0,r=0;r<t;++r){s=s+a.charCodeAt(r)&536870911
s=s+((s&524287)<<10)&536870911
s^=s>>6}s=s+((s&67108863)<<3)&536870911
s^=s>>11
return s+((s&16383)<<15)&536870911},
gq(a){return A.R(u.N)},
$ip:1,
$il:1}
A.aZ.prototype={
h(a){return"LateInitializationError: "+this.a}}
A.ab.prototype={}
A.b0.prototype={
gj(){var t=this.d
return t==null?this.$ti.c.a(t):t},
i(){var t,s=this,r=s.a,q=J.fb(r),p=q.gm(r)
if(s.b!==p)throw A.a(A.V(r))
t=s.c
if(t>=p){s.d=null
return!1}s.d=q.an(r,t);++s.c
return!0}}
A.aS.prototype={}
A.aa.prototype={
gD(a){return this.gm(this)===0},
h(a){return A.cg(this)},
gap(){return new A.a3(this.aZ(),A.a4(this).l("a3<an<1,2>>"))},
aZ(){var t=this
return function(){var s=0,r=1,q=[],p,o,n
return function $async$gap(a,b,c){if(b===1){q.push(c)
s=r}for(;;)switch(s){case 0:p=t.gE(),p=p.gp(p),o=A.a4(t).l("an<1,2>")
case 2:if(!p.i()){s=3
break}n=p.gj()
s=4
return a.b=new A.an(n,t.I(0,n),o),1
case 4:s=2
break
case 3:return 0
case 1:return a.c=q.at(-1),3}}}},
$iM:1}
A.ac.prototype={
L(){var t=this,s=t.$map
if(s==null){s=new A.ak(t.$ti.l("ak<1,2>"))
A.d9(t.a,s)
t.$map=s}return s},
I(a,b){return this.L().I(0,b)},
t(a,b){this.L().t(0,b)},
gE(){var t=this.L()
return new A.L(t,A.a4(t).l("L<1>"))},
gm(a){return this.L().a}}
A.au.prototype={}
A.bI.prototype={
n(a){var t,s,r=this,q=new RegExp(r.a).exec(a)
if(q==null)return null
t=Object.create(null)
s=r.b
if(s!==-1)t.arguments=q[s+1]
s=r.c
if(s!==-1)t.argumentsExpr=q[s+1]
s=r.d
if(s!==-1)t.expr=q[s+1]
s=r.e
if(s!==-1)t.method=q[s+1]
s=r.f
if(s!==-1)t.receiver=q[s+1]
return t}}
A.aq.prototype={
h(a){return"Null check operator used on a null value"}}
A.aX.prototype={
h(a){var t,s=this,r="NoSuchMethodError: method not found: '",q=s.b
if(q==null)return"NoSuchMethodError: "+s.a
t=s.c
if(t==null)return r+q+"' ("+s.a+")"
return r+q+"' on '"+t+"' ("+s.a+")"}}
A.ba.prototype={
h(a){var t=this.a
return t.length===0?"Error":"Error: "+t}}
A.bu.prototype={
h(a){return"Throw of null ('"+(this.a===null?"null":"undefined")+"' from JavaScript)"}}
A.J.prototype={
h(a){var t=this.constructor,s=t==null?null:t.name
return"Closure '"+A.dj(s==null?"unknown":s)+"'"},
gbb(){return this},
$C:"$1",
$R:1,
$D:null}
A.bn.prototype={$C:"$0",$R:0}
A.bo.prototype={$C:"$2",$R:2}
A.bH.prototype={}
A.bG.prototype={
h(a){var t=this.$static_name
if(t==null)return"Closure of unknown static method"
return"Closure '"+A.dj(t)+"'"}}
A.a9.prototype={
H(a,b){if(b==null)return!1
if(this===b)return!0
if(!(b instanceof A.a9))return!1
return this.$_target===b.$_target&&this.a===b.a},
gk(a){return(A.dd(this.a)^A.ar(this.$_target))>>>0},
h(a){return"Closure '"+this.$_name+"' of "+("Instance of '"+A.b5(this.a)+"'")}}
A.b7.prototype={
h(a){return"RuntimeError: "+this.a}}
A.K.prototype={
gm(a){return this.a},
gD(a){return this.a===0},
gE(){return new A.L(this,A.a4(this).l("L<1>"))},
I(a,b){var t,s,r,q,p=null
if(typeof b=="string"){t=this.b
if(t==null)return p
s=t[b]
r=s==null?p:s.b
return r}else if(typeof b=="number"&&(b&0x3fffffff)===b){q=this.c
if(q==null)return p
s=q[b]
r=s==null?p:s.b
return r}else return this.b_(b)},
b_(a){var t,s,r=this.d
if(r==null)return null
t=this.aL(r,a)
s=this.a2(t,a)
if(s<0)return null
return t[s].b},
aB(a,b,c){var t,s,r,q,p,o,n=this
if(typeof b=="string"){t=n.b
n.a9(t==null?n.b=n.V():t,b,c)}else if(typeof b=="number"&&(b&0x3fffffff)===b){s=n.c
n.a9(s==null?n.c=n.V():s,b,c)}else{r=n.d
if(r==null)r=n.d=n.V()
q=n.a1(b)
p=r[q]
if(p==null)r[q]=[n.W(b,c)]
else{o=n.a2(p,b)
if(o>=0)p[o].b=c
else p.push(n.W(b,c))}}},
t(a,b){var t=this,s=t.e,r=t.r
while(s!=null){b.$2(s.a,s.b)
if(r!==t.r)throw A.a(A.V(t))
s=s.c}},
a9(a,b,c){var t=a[b]
if(t==null)a[b]=this.W(b,c)
else t.b=c},
W(a,b){var t=this,s=new A.bs(a,b)
if(t.e==null)t.e=t.f=s
else t.f=t.f.c=s;++t.a
t.r=t.r+1&1073741823
return s},
a1(a){return J.cd(a)&1073741823},
aL(a,b){return a[this.a1(b)]},
a2(a,b){var t,s
if(a==null)return-1
t=a.length
for(s=0;s<t;++s)if(J.ct(a[s].a,b))return s
return-1},
h(a){return A.cg(this)},
V(){var t=Object.create(null)
t["<non-identifier-key>"]=t
delete t["<non-identifier-key>"]
return t}}
A.bs.prototype={}
A.L.prototype={
gm(a){return this.a.a},
gD(a){return this.a.a===0},
gp(a){var t=this.a
return new A.b_(t,t.r,t.e)}}
A.b_.prototype={
gj(){return this.d},
i(){var t,s=this,r=s.a
if(s.b!==r.r)throw A.a(A.V(r))
t=s.c
if(t==null){s.d=null
return!1}else{s.d=t.a
s.c=t.c
return!0}}}
A.ak.prototype={
a1(a){return A.f8(a)&1073741823},
a2(a,b){var t,s
if(a==null)return-1
t=a.length
for(s=0;s<t;++s)if(J.ct(a[s].a,b))return s
return-1}}
A.c6.prototype={
$1(a){return this.a(a)},
$S:2}
A.c7.prototype={
$2(a,b){return this.a(a,b)},
$S:5}
A.c8.prototype={
$1(a){return this.a(a)},
$S:6}
A.ap.prototype={}
A.a0.prototype={
gm(a){return a.length},
$iah:1}
A.ao.prototype={$ix:1}
A.b1.prototype={
gq(a){return B.R},
$ip:1}
A.b2.prototype={
gq(a){return B.S},
gm(a){return a.length},
$ip:1}
A.aA.prototype={}
A.aB.prototype={}
A.u.prototype={
l(a){return A.c0(v.typeUniverse,this,a)},
aJ(a){return A.ek(v.typeUniverse,this,a)}}
A.bd.prototype={}
A.be.prototype={
h(a){return A.q(this.a,null)}}
A.bc.prototype={
h(a){return this.a}}
A.aD.prototype={}
A.aC.prototype={
gj(){return this.b},
aQ(a,b){var t,s,r
a=a
b=b
t=this.a
for(;;)try{s=t(this,a,b)
return s}catch(r){b=r
a=1}},
i(){var t,s,r,q,p=this,o=null,n=0
for(;;){t=p.d
if(t!=null)try{if(t.i()){p.b=t.gj()
return!0}else p.d=null}catch(s){o=s
n=1
p.d=null}r=p.aQ(n,o)
if(1===r)return!0
if(0===r){p.b=null
q=p.e
if(q==null||q.length===0){p.a=A.cT
return!1}p.a=q.pop()
n=0
o=null
continue}if(2===r){n=0
o=null
continue}if(3===r){o=p.c
p.c=null
q=p.e
if(q==null||q.length===0){p.b=null
p.a=A.cT
throw o
return!1}p.a=q.pop()
n=1
continue}throw A.a(A.dV("sync*"))}return!1},
bc(a){var t,s,r=this
if(a instanceof A.a3){t=a.a()
s=r.e
if(s==null)s=r.e=[]
s.push(r.a)
r.a=t
return 2}else{r.d=J.cu(a)
return 2}}}
A.a3.prototype={
gp(a){return new A.aC(this.a())}}
A.z.prototype={
gp(a){return new A.b0(a,a.length,A.aJ(a).l("b0<z.E>"))},
an(a,b){return a[b]},
gav(a){return a.length!==0},
h(a){return A.cC(a,"[","]")}}
A.A.prototype={
t(a,b){var t,s,r,q
for(t=this.gE(),t=t.gp(t),s=A.a4(this).l("A.V");t.i();){r=t.gj()
q=this.I(0,r)
b.$2(r,q==null?s.a(q):q)}},
gm(a){var t=this.gE()
return t.gm(t)},
gD(a){var t=this.gE()
return t.gD(t)},
h(a){return A.cg(this)},
$iM:1}
A.bt.prototype={
$2(a,b){var t,s=this.a
if(!s.a)this.b.a+=", "
s.a=!1
s=this.b
t=A.f(a)
s.a=(s.a+=t)+": "
t=A.f(b)
s.a+=t},
$S:3}
A.bk.prototype={
ga_(){return B.x}}
A.bm.prototype={
Z(a){var t=a.length
if(t===0)return""
t=new A.bL("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_").aY(a,0,t,!0)
t.toString
return A.dW(t)}}
A.bL.prototype={
aY(a,b,c,d){var t,s=this.a,r=(s&3)+(c-b),q=B.c.aT(r,3),p=q*4
if(r-q*3>0)p+=4
t=new Uint8Array(p)
this.a=A.e1(this.b,a,b,c,!0,t,0,s)
if(p>0)return t
return null}}
A.bl.prototype={
Z(a){var t,s,r,q=A.cH(0,null,a.length)
if(0===q)return new Uint8Array(0)
t=new A.bK()
s=t.aX(a,0,q)
s.toString
r=t.a
if(r<-1)A.a8(A.X("Missing padding character",a,q))
if(r>0)A.a8(A.X("Invalid length, must be multiple of four",a,q))
t.a=-1
return s}}
A.bK.prototype={
aX(a,b,c){var t,s=this,r=s.a
if(r<0){s.a=A.cO(a,b,c,r)
return null}if(b===c)return new Uint8Array(0)
t=A.dZ(a,b,c,r)
s.a=A.e0(a,b,c,t,0,s.a)
return t}}
A.aO.prototype={}
A.aQ.prototype={}
A.al.prototype={
h(a){var t=A.aR(this.a)
return(this.b!=null?"Converting object to an encodable object failed:":"Converting object did not return an encodable object:")+" "+t}}
A.aY.prototype={
h(a){return"Cyclic error in JSON stringify"}}
A.bq.prototype={
ao(a,b){var t=A.e3(a,this.ga_().b,null)
return t},
ga_(){return B.M}}
A.br.prototype={}
A.bP.prototype={
aA(a){var t,s,r,q,p,o,n=a.length
for(t=this.c,s=0,r=0;r<n;++r){q=a.charCodeAt(r)
if(q>92){if(q>=55296){p=q&64512
if(p===55296){o=r+1
o=!(o<n&&(a.charCodeAt(o)&64512)===56320)}else o=!1
if(!o)if(p===56320){p=r-1
p=!(p>=0&&(a.charCodeAt(p)&64512)===55296)}else p=!1
else p=!0
if(p){if(r>s)t.a+=B.d.v(a,s,r)
s=r+1
p=A.n(92)
t.a+=p
p=A.n(117)
t.a+=p
p=A.n(100)
t.a+=p
p=q>>>8&15
p=A.n(p<10?48+p:87+p)
t.a+=p
p=q>>>4&15
p=A.n(p<10?48+p:87+p)
t.a+=p
p=q&15
p=A.n(p<10?48+p:87+p)
t.a+=p}}continue}if(q<32){if(r>s)t.a+=B.d.v(a,s,r)
s=r+1
p=A.n(92)
t.a+=p
switch(q){case 8:p=A.n(98)
t.a+=p
break
case 9:p=A.n(116)
t.a+=p
break
case 10:p=A.n(110)
t.a+=p
break
case 12:p=A.n(102)
t.a+=p
break
case 13:p=A.n(114)
t.a+=p
break
default:p=A.n(117)
t.a+=p
p=A.n(48)
t.a=(t.a+=p)+p
p=q>>>4&15
p=A.n(p<10?48+p:87+p)
t.a+=p
p=q&15
p=A.n(p<10?48+p:87+p)
t.a+=p
break}}else if(q===34||q===92){if(r>s)t.a+=B.d.v(a,s,r)
s=r+1
p=A.n(92)
t.a+=p
p=A.n(q)
t.a+=p}}if(s===0)t.a+=a
else if(s<n)t.a+=B.d.v(a,s,n)},
R(a){var t,s,r,q
for(t=this.a,s=t.length,r=0;r<s;++r){q=t[r]
if(a==null?q==null:a===q)throw A.a(new A.aY(a,null))}t.push(a)},
N(a){var t,s,r,q,p=this
if(p.az(a))return
p.R(a)
try{t=p.b.$1(a)
if(!p.az(t)){r=A.cD(a,null,p.gae())
throw A.a(r)}p.a.pop()}catch(q){s=A.fq(q)
r=A.cD(a,s,p.gae())
throw A.a(r)}},
az(a){var t,s,r=this
if(typeof a=="number"){if(!isFinite(a))return!1
r.c.a+=B.b.h(a)
return!0}else if(a===!0){r.c.a+="true"
return!0}else if(a===!1){r.c.a+="false"
return!0}else if(a==null){r.c.a+="null"
return!0}else if(typeof a=="string"){t=r.c
t.a+='"'
r.aA(a)
t.a+='"'
return!0}else if(u.j.b(a)){r.R(a)
r.b9(a)
r.a.pop()
return!0}else if(u.f.b(a)){r.R(a)
s=r.ba(a)
r.a.pop()
return s}else return!1},
b9(a){var t,s=this.c
s.a+="["
if(J.dz(a)){this.N(a[0])
for(t=1;t<a.length;++t){s.a+=","
this.N(a[t])}}s.a+="]"},
ba(a){var t,s,r,q,p,o=this,n={}
if(a.gD(a)){o.c.a+="{}"
return!0}t=a.gm(a)*2
s=A.dO(t,null,u.X)
r=n.a=0
n.b=!0
a.t(0,new A.bQ(n,s))
if(!n.b)return!1
q=o.c
q.a+="{"
for(p='"';r<t;r+=2,p=',"'){q.a+=p
o.aA(A.d0(s[r]))
q.a+='":'
o.N(s[r+1])}q.a+="}"
return!0}}
A.bQ.prototype={
$2(a,b){var t,s,r,q
if(typeof a!="string")this.a.b=!1
t=this.b
s=this.a
r=s.a
q=s.a=r+1
t[r]=a
s.a=q+1
t[q]=b},
$S:3}
A.bO.prototype={
gae(){var t=this.c.a
return t.charCodeAt(0)==0?t:t}}
A.bM.prototype={
h(a){return this.S()}}
A.c.prototype={}
A.aM.prototype={
h(a){var t=this.a
if(t!=null)return"Assertion failed: "+A.aR(t)
return"Assertion failed"}}
A.ay.prototype={}
A.D.prototype={
gU(){return"Invalid argument"+(!this.a?"(s)":"")},
gT(){return""},
h(a){var t=this,s=t.c,r=s==null?"":" ("+s+")",q=t.d,p=q==null?"":": "+q,o=t.gU()+r+p
if(!t.a)return o
return o+t.gT()+": "+A.aR(t.ga3())},
ga3(){return this.b}}
A.as.prototype={
ga3(){return this.b},
gU(){return"RangeError"},
gT(){var t,s=this.e,r=this.f
if(s==null)t=r!=null?": Not less than or equal to "+A.f(r):""
else if(r==null)t=": Not greater than or equal to "+A.f(s)
else if(r>s)t=": Not in inclusive range "+A.f(s)+".."+A.f(r)
else t=r<s?": Valid value range is empty":": Only valid value is "+A.f(s)
return t}}
A.aT.prototype={
ga3(){return this.b},
gU(){return"RangeError"},
gT(){if(this.b<0)return": index must not be negative"
var t=this.f
if(t===0)return": no indices are valid"
return": index should be less than "+t}}
A.az.prototype={
h(a){return"Unsupported operation: "+this.a}}
A.b9.prototype={
h(a){return"UnimplementedError: "+this.a}}
A.aw.prototype={
h(a){return"Bad state: "+this.a}}
A.aP.prototype={
h(a){var t=this.a
if(t==null)return"Concurrent modification during iteration."
return"Concurrent modification during iteration: "+A.aR(t)+"."}}
A.b3.prototype={
h(a){return"Out of Memory"},
$ic:1}
A.av.prototype={
h(a){return"Stack Overflow"},
$ic:1}
A.W.prototype={
h(a){var t,s,r,q,p,o,n,m,l,k,j,i=this.a,h=""!==i?"FormatException: "+i:"FormatException",g=this.c,f=this.b
if(typeof f=="string"){if(g!=null)t=g<0||g>f.length
else t=!1
if(t)g=null
if(g==null){if(f.length>78)f=B.d.v(f,0,75)+"..."
return h+"\n"+f}for(s=1,r=0,q=!1,p=0;p<g;++p){o=f.charCodeAt(p)
if(o===10){if(r!==p||!q)++s
r=p+1
q=!1}else if(o===13){++s
r=p+1
q=!0}}h=s>1?h+(" (at line "+s+", character "+(g-r+1)+")\n"):h+(" (at character "+(g+1)+")\n")
n=f.length
for(p=g;p<n;++p){o=f.charCodeAt(p)
if(o===10||o===13){n=p
break}}m=""
if(n-r>78){l="..."
if(g-r<75){k=r+75
j=r}else{if(n-g<75){j=n-75
k=n
l=""}else{j=g-36
k=g+36}m="..."}}else{k=n
j=r
l=""}return h+m+B.d.v(f,j,k)+l+"\n"+B.d.a6(" ",g-j+m.length)+"^\n"}else return g!=null?h+(" (at offset "+A.f(g)+")"):h}}
A.Y.prototype={
gm(a){var t,s=this.gp(this)
for(t=0;s.i();)++t
return t},
an(a,b){var t,s
A.cG(b,"index")
t=this.gp(this)
for(s=b;t.i();){if(s===0)return t.gj();--s}throw A.a(A.dK(b,b-s,this,"index"))},
h(a){return A.dN(this,"(",")")}}
A.an.prototype={
h(a){return"MapEntry("+A.f(this.a)+": "+A.f(this.b)+")"}}
A.N.prototype={
gk(a){return A.d.prototype.gk.call(this,0)},
h(a){return"null"}}
A.d.prototype={$id:1,
H(a,b){return this===b},
gk(a){return A.ar(this)},
h(a){return"Instance of '"+A.b5(this)+"'"},
gq(a){return A.fd(this)},
toString(){return this.h(this)}}
A.ax.prototype={
h(a){var t=this.a
return t.charCodeAt(0)==0?t:t}}
A.a1.prototype={
S(){return"RunMode."+this.b}}
A.b6.prototype={
S(){return"RunEnd."+this.b}}
A.t.prototype={
S(){return"ItemKind."+this.b}}
A.w.prototype={}
A.B.prototype={}
A.y.prototype={}
A.o.prototype={}
A.bv.prototype={
a5(){var t=this
return A.am(["rules",1,"mode",t.a.b,"seed",t.b,"score",t.c,"metres",t.d,"seconds",t.x,"cans",t.e,"rolls",t.f,"dents",t.r,"bestPop",t.w,"finished",t.y,"record",t.z],u.N,u.z)}}
A.b8.prototype={
aF(a,b){var t,s,r=this,q=A.k([1,r.a.a],u.t)
for(t=r.b,s=0;s<32;s+=8)q.push(B.c.B(t,s)&255)
B.a.aV(r.a0,q)
r.af()},
gu(){var t,s,r,q
for(t=new A.aC(B.O.gap().a());t.i();){s=t.b
r=s.a
q=s.b
if(this.as>=r)return q}return 1},
aD(a){var t=B.b.G(B.b.al(a,-1,1)*100)+100
if(t!==B.b.G(this.p4*100)+100)this.A(t)},
b4(){return this.A(201)},
b6(){if(this.R8)this.A(202)},
b2(){return this.A(205)},
A(a){var t,s,r=this
if(r.k3!=null)return
t=r.RG
s=t-r.ar
r.ar=t
for(t=r.a0;s>127;s=B.c.B(s,7))t.push(s&127|128)
t.push(s)
t.push(a)
r.aI(a)},
aI(a){var t=this
A:{if(201===a){t.R8=!0
if(t.k1&&t.Q===0){t.y=8.4
t.k1=!1
t.id=t.cy=0
t.p2.push(new A.o("hop","",0))}break A}if(202===a){t.R8=!1
break A}if(203===a||204===a){if(!t.k1&&t.cx===0&&t.cy>0.06){t.cx=(a===204?2:-2)*3.141592653589793
t.p2.push(new A.o("flick","",0))}break A}if(205===a){t.aP()
break A}t.p4=(a-100)/100}},
aP(){var t,s,r,q=this
if(q.ax>0||q.Q>0||q.dx>0)return
t=q.as
if(t<33)return q.p2.push(new A.o("flat","flat",0))
s=B.b.G(t)
r=s*5*q.gu()
q.go=Math.max(q.go,s)
q.at+=r
t=q.as>=100?"redline":"pop"
q.p2.push(new A.o("pop",t,r))
t=q.as
q.ax=q.ay=1+t/100*2
q.ch=t},
aW(a){var t=this,s=t.rx=Math.min(t.rx+a,0.1)
while(s>=0.008333333333333333){t.ry=t.e
t.to=t.f
t.x1=t.r
t.x2=t.CW
t.a8()
s=t.rx-=0.008333333333333333}},
J(a,b){return a+(b-a)*(this.rx/0.008333333333333333)},
X(){var t=this.xr=this.xr+1831565813>>>0,s=A.cK((t^t>>>15)>>>0,(t|1)>>>0)
s=s+A.cK((s^s>>>7)>>>0,(s|61)>>>0)>>>0^s
return((s^s>>>14)>>>0)/4294967296},
af(){var t,s=this,r=s.c-60
for(;;){t=s.y1
if(!(t<s.e+760&&t<r))break
s.aM()}},
b0(a){return B.a.aj(this.ok,new A.bD(a))||B.a.aj(this.p1,new A.bE(a))},
O(a){var t,s,r,q
for(t=this.p1,s=t.length,r=0;r<s;++r){q=t[r]
if(a>q.a&&a<q.b)return q}return null},
ab(a,b){var t,s,r,q,p
for(t=this.ok,s=t.length,r=0;r<s;++r){q=t[r]
p=q.a
if(a>=p&&a<=q.b&&Math.abs(b-q.c)<q.d+0.6)return(a-p)/(q.b-p)*q.e}return this.O(a)!=null?-99:0},
aM(){var t,s,r,q,p,o=this,n=o.y1,m=o.X()<0.5?-1:1,l=new A.bB(o,n),k=new A.bA(l),j=new A.bC(o,n),i=new A.bw(o,n),h=o.y2++
switch(h<6?h:B.b.au(o.X()*8)){case 0:k.$4(0,m*3.6,-m*3.6,9)
t=58
break
case 1:l.$3(B.e,26,-1.5)
l.$3(B.e,26,1.5)
k.$5(12,0,0,7,new A.bx())
t=62
break
case 2:s=m*2
j.$4(8,s,2.6,1.9)
k.$5(20,s,0,6,new A.by())
l.$4(B.l,34,m,3.6)
t=84
break
case 3:s=m*2.6
l.$3(B.o,8,s)
r=-m
l.$3(B.n,32,r*2.6)
l.$3(B.o,56,m*3)
k.$4(4,r*3,r*2,3)
k.$4(26,s,s,3)
r*=2.4
k.$4(50,r,r,3)
t=76
break
case 4:for(s=m*4.6,q=0;q<5;++q){p=B.N[q]
if(p!==s)l.$3(B.J,24,p)}k.$4(4,0,s,4)
k.$4(30,0,0,5)
t=66
break
case 5:j.$4(10,0,5.4,1.9)
o.p1.push(new A.y(n+18,n+50))
k.$5(22,0,0,7,new A.bz())
t=88
break
case 6:i.$2(30,m*3)
i.$2(58,-m*3)
k.$4(8,0,0,3)
k.$4(38,0,0,4)
t=78
break
default:l.$3(B.n,20,0)
l.$3(B.e,20,m*3.2)
s=-m*3.6
k.$4(12,s,s,5)
t=52}o.y1=o.y1+(t+Math.max(6,26-h*1.2))},
M(a,b,c){this.at+=c
this.p2.push(new A.o(a,b,c))},
K(a){var t=this
if(t.db>0||t.dx>0)return;++t.fr
t.db=1.9
t.w*=0.4
t.cx=t.CW=0
t.p2.push(new A.o("dent",a,0))
if(t.fr>=3)t.dx=1.1},
a8(){var t,s,r,q,p,o,n,m=this;++m.RG
if(m.k3!=null){t=A.bh(m.w,0,1.3)
m.w=t
m.e=m.e+t*0.008333333333333333
t=Math.max(0,m.r-0.06666666666666667)
m.r=t
m.k1=t===0
m.x=A.bh(m.x,0,6)
return}if(m.Q===0)m.z+=0.008333333333333333
m.af()
t=m.Q
if(t>0){s=B.b.ak(t/0.8)
r=Math.max(0,m.Q-0.008333333333333333)
m.Q=r
q=B.b.ak(r/0.8)
if(t===2.4||q!==s){t=q>0?""+q:"go"
m.p2.push(new A.o("count",t,0))}return}t=m.dx
if(t>0){t=Math.max(0,t-0.008333333333333333)
m.dx=t
r=A.bh(m.w,0,3)
m.w=r
m.e=m.e+r*0.008333333333333333
m.r=Math.max(0,m.r-0.075)
if(t===0)m.aa(B.P)
return}m.db=Math.max(0,m.db-0.008333333333333333)
t=m.ax
if(t>0){t=Math.max(0,t-0.008333333333333333)
m.ax=t
m.as=Math.max(0,m.as-m.ch/m.ay*0.008333333333333333)
if(t===0)m.p2.push(new A.o("empty","",0))}t=m.e
r=Math.min(10,t/240)
p=m.ax>0
o=p?17:0
n=27+r+o
o=m.w
if(o>=n)r=1.6
else r=p?3.4:1.5
r=A.bh(o,n,r)
m.w=r
r*=0.008333333333333333
m.e=t+r
m.at=m.at+r*m.gu()
r=m.x
t=m.p4
p=m.k1
o=p?9:5
o=A.bh(r,t*13.5,o)
m.x=o
m.f=B.b.al(m.f+o*0.008333333333333333,-6.2,6.2)
if(p)m.aR()
else m.aK()
if(m.as>=130){m.as=45
m.K("burst")}t=m.k4
B.a.t(t,m.gaN())
for(;;){if(!(t.length!==0&&B.a.gC(t).b<m.e-12))break
B.a.F(t,0)}t=m.ok
for(;;){if(!(t.length!==0&&B.a.gC(t).b<m.e-14))break
B.a.F(t,0)}t=m.p1
for(;;){if(!(t.length!==0&&B.a.gC(t).b<m.e-14))break
B.a.F(t,0)}if(m.e>=m.c)m.aa(B.r)},
aR(){var t=this,s=t.ab(t.e,t.f),r=t.r
if(s>r-0.5){t.dy=s>r?(s-r)/0.008333333333333333*0.72:0
t.r=s
t.y=0
return}t.k1=!1
t.id=t.cy=0
t.y=Math.max(t.y,Math.min(7.6,t.dy))
if(r>1)t.p2.push(new A.o("launch","",0))},
aK(){var t,s,r,q,p,o=this,n=o.ab(o.e,o.f),m=o.cy+=0.008333333333333333
m=o.R8&&o.y<1.5&&m>0.22&&o.cx===0&&o.r>-0.3
o.k2=m
t=o.y
s=o.d
t=o.y=t-(m?s*0.28:s)*0.008333333333333333
m=m?o.y=Math.max(t,-2.5):t
o.r=o.r+m*0.008333333333333333
m=o.cx
if(m!==0){r=Math.min(Math.abs(m),0.09666666666666666)*J.dB(m)
m=o.cx-=r
o.CW+=r
if(Math.abs(m)<0.0001){o.cx=o.CW=0;++o.fy
m=++o.id
o.as+=7
m=m>1?"again":"roll"
o.M("trick",m,300*o.gu())}}q=o.O(o.e)
m=q==null
if(!m&&o.r<-3.2){o.K("gap")
o.e=q.b+1
o.r=o.y=0
o.k1=!0
o.k2=!1}else if(m&&o.r<=n){m=o.cx
p=o.cy>0.9||o.id>0
o.r=n
o.k1=!0
o.k2=!1
o.y=o.dy=o.cx=o.CW=0
if(Math.abs(m)>0.9)return o.K("lid")
m=p?"clean":""
o.p2.push(new A.o("land",m,0))
m=o.as
if(p)t=10
else t=o.cy>0.5?3:0
o.as=m+t}},
aO(a){var t,s,r,q=this,p=a.d
if(p!==0&&!a.w)a.f=A.bg(q.z*0.9+a.e)*p
t=a.b-q.e
if(a.r||t>3)return
s=Math.abs(a.f-q.f)
r=a.a
if(r===B.m){if(Math.abs(t)<1.7&&s<1.5&&Math.abs(a.c-q.r-0.7)<1.6){a.r=a.w=!0;++q.fx
p=q.as
q.as=Math.min(p+1.2,Math.max(p,112))
q.at=q.at+10*q.gu()
q.p2.push(new A.o("can","",0))}}else if(r===B.l){if(t<0){a.r=!0
if(s<3.1&&Math.abs(a.c-q.r-1)<2.9){p=q.gu()
q.as+=6
q.M("gate","gate",250*p)}}}else if(Math.abs(t)<1.5&&s<r.c+0.72&&q.r<r.d){a.r=!0
p=r.e
if(p)a.w=!0
if(p&&q.ax>0){q.p3=a
q.M("smash","smash",150*q.gu())}else if(q.db<=0){q.p3=a
q.K(p?"soft":"rock")}else if(!p)a.r=!1}else if(t<-1.5){a.r=!0
if(!r.e&&s<r.c+1.75&&q.db<=0){p=q.gu()
q.as+=4
q.M("near","near",100*p)}}},
aa(a){var t=this
t.k3=a
t.aq=B.b.au(Math.min(t.e,t.c))},
gaw(){var t,s,r,q=this,p=q.k3
if(p==null)p=null
else{t=B.b.G(q.at)
s=q.aq
r=B.b.G(q.z*100)
p=new A.bv(q.a,q.b,t,s,q.fx,q.fy,q.fr,q.go,r/100,p===B.r,B.v.ga_().Z(q.a0))}return p}}
A.bD.prototype={
$1(a){var t=this.a
return t>a.a-30&&t<a.b+30},
$S:9}
A.bE.prototype={
$1(a){var t=this.a
return t>a.a-30&&t<a.b+30},
$S:10}
A.bB.prototype={
$4(a,b,c,d){return this.a.k4.push(new A.w(a,this.b+b,d,0,0,c))},
$3(a,b,c){return this.$4(a,b,c,0)},
$S:11}
A.bA.prototype={
$5(a,b,c,d,e){var t,s,r,q,p,o,n,m
for(t=e==null,s=d-1,r=c-b,q=this.a,p=0;p<d;++p){o=p/s
n=A.bg(3.141592653589793*(0.5-o))
m=t?0.95:e.$1(o)
q.$4(B.m,a+p*4.4,b+r*(0.5-0.5*n),m)}},
$4(a,b,c,d){return this.$5(a,b,c,d,null)},
$S:12}
A.bC.prototype={
$4(a,b,c,d){var t=this.b+a
return this.a.ok.push(new A.B(t,t+8,b,c,d))},
$S:13}
A.bw.prototype={
$2(a,b){var t=this.a
return t.k4.push(new A.w(B.I,this.b+a,0,3.4,t.X()*6,b))},
$S:14}
A.bx.prototype={
$1(a){return 0.95+2.1*Math.max(0,A.bg(3.141592653589793*a))},
$S:1}
A.by.prototype={
$1(a){return 3.1+1.6*A.bg(3.141592653589793*a)},
$S:1}
A.bz.prototype={
$1(a){return 3+0.9*A.bg(3.141592653589793*a)},
$S:1}
A.bF.prototype={
$1(a){var t=this.a,s=t.p2,r=0
for(;;){if(!(r<a&&t.k3==null))break
t.a8()
B.a.am(s)
if(t.RG>216e3)throw A.a(B.F);++r}},
$S:15}
A.ca.prototype={
$2(a,b){return A.ec(A.cJ(A.dJ(B.p,a),b)).b},
$S:16}
A.cb.prototype={
$1(a){return B.j.ao(A.dU(a).gaw().a5(),null)},
$S:17}
A.G.prototype={
P(){var t,s,r=this,q=r.c,p=r.d,o=r.a
for(;;){if(q.length!==0)t=o.length===0||B.a.gC(q)!==B.a.gC(o)
else t=!1
if(!t)break
B.a.F(q,0)
B.a.F(p,0)}for(s=q.length,t=r.b;s<o.length;++s){q.push(o[s])
p.push(t.$1(o[s]))}}}
A.c3.prototype={
$2(a,b){this.a[a]=b
return b},
$S:18}
A.bR.prototype={
aG(a){var t,s=this,r=s.b
r.items=s.gad().d
r.ramps=s.gag().d
r.gaps=s.gac().d
r.events=s.c
t=s.a
r.length=t.c
r.level=A.aH(new A.bV(s))
r.gap=A.aH(new A.bW(s))
r.steer=A.aH(t.gaC())
r.press=A.c2(t.gb3())
r.release=A.c2(t.gb5())
r.flick=A.aH(new A.bX(s))
r.pop=A.c2(t.gb1())
r.advance=A.aH(new A.bY(s))
r.result=A.c2(new A.bZ(s))
s.ai()},
gad(){var t,s,r=this,q=r.d
if(q===$){t=A.k([],u.n)
s=A.k([],u.O)
r.d!==$&&A.cs()
q=r.d=new A.G(r.a.k4,new A.bT(),t,s,u.Q)}return q},
gag(){var t,s,r=this,q=r.e
if(q===$){t=A.k([],u.c)
s=A.k([],u.O)
r.e!==$&&A.cs()
q=r.e=new A.G(r.a.ok,new A.bU(),t,s,u.A)}return q},
gac(){var t,s,r=this,q=r.f
if(q===$){t=A.k([],u.J)
s=A.k([],u.O)
r.f!==$&&A.cs()
q=r.f=new A.G(r.a.p1,new A.bS(),t,s,u.v)}return q},
ai(){var t,s,r,q,p,o,n,m,l,k,j=this,i=j.gad()
i.P()
j.gag().P()
j.gac().P()
for(t=j.a,s=t.k4,r=0;r<s.length;++r){q=s[r]
p=i.d[r]
if(q.d!==0)p.x=q.f
if(q.r)p.done=!0
if(q.w)p.gone=!0}for(i=t.p2,s=i.length,o=j.c,n=u.N,m=u.X,l=0;l<i.length;i.length===s||(0,A.dg)(i),++l){k=i[l]
o.push(A.bf(A.am(["kind",k.a,"text",k.b,"points",k.c],n,m)))}B.a.am(i)
i=j.b
i.s=t.J(t.ry,t.e)
i.x=t.J(t.to,t.f)
i.y=t.J(t.x1,t.r)
s=t.CW
j=s===0?0:t.J(t.x2,s)
i.turn=j
i.v=t.w
i.vx=t.x
i.vy=t.y
i.left=t.cx
i.ground=t.k1
i.glide=t.k2
i.hold=t.R8
i.t=t.z
i.wait=t.Q
i.dying=t.dx
i.safe=t.db
s=t.k3
j=s==null?null:s.b
if(j==null)j=""
i.over=j
i.p=t.as
i.mult=t.gu()
i.boost=t.ax
i.long=t.ay
i.score=t.at
i.cans=t.fx
i.rolls=t.fy
i.dents=t.fr
i.topPop=t.go
t=t.p3
t=t==null?null:A.bf(A.am(["k",t.a.b],n,m))
i.hit=t}}
A.bV.prototype={
$1(a){return this.a.a.b0(a)},
$S:4}
A.bW.prototype={
$1(a){return this.a.a.O(a)!=null},
$S:4}
A.bX.prototype={
$1(a){var t=a?204:203
return this.a.a.A(t)},
$S:19}
A.bY.prototype={
$1(a){var t=this.a
t.a.aW(a)
t.ai()},
$S:20}
A.bZ.prototype={
$0(){var t=this.a.a.gaw()
return B.j.ao(t==null?null:t.a5(),null)},
$S:21}
A.bT.prototype={
$1(a){return A.bf(A.am(["k",a.a.b,"s",a.b,"x",a.f,"y",a.c],u.N,u.X))},
$S:22}
A.bU.prototype={
$1(a){return A.bf(A.am(["a",a.a,"b",a.b,"x",a.c,"w",a.d,"h",a.e],u.N,u.X))},
$S:23}
A.bS.prototype={
$1(a){return A.bf(A.am(["a",a.a,"b",a.b],u.N,u.X))},
$S:24};(function aliases(){var t=J.F.prototype
t.aE=t.h})();(function installTearOffs(){var t=hunkHelpers._static_1,s=hunkHelpers._instance_1u,r=hunkHelpers._instance_0u
t(A,"f9","eD",2)
var q
s(q=A.b8.prototype,"gaC","aD",7)
r(q,"gb3","b4",0)
r(q,"gb5","b6",0)
r(q,"gb1","b2",0)
s(q,"gaN","aO",8)})();(function inheritance(){var t=hunkHelpers.mixin,s=hunkHelpers.inherit,r=hunkHelpers.inheritMany
s(A.d,null)
r(A.d,[A.ce,J.aU,A.au,J.aL,A.c,A.Y,A.b0,A.aS,A.aa,A.bI,A.bu,A.J,A.A,A.bs,A.b_,A.u,A.bd,A.be,A.aC,A.z,A.aO,A.aQ,A.bL,A.bK,A.bP,A.bM,A.b3,A.av,A.W,A.an,A.N,A.ax,A.w,A.B,A.y,A.o,A.bv,A.b8,A.G,A.bR])
r(J.aU,[J.aW,J.ad,J.ai,J.ag,J.aj,J.af,J.a_])
r(J.ai,[J.F,J.h,A.ap])
r(J.F,[J.b4,J.a2,J.E])
s(J.aV,A.au)
s(J.bp,J.h)
r(J.af,[J.Z,J.ae])
r(A.c,[A.aZ,A.ay,A.aX,A.ba,A.b7,A.bc,A.al,A.aM,A.D,A.az,A.b9,A.aw,A.aP])
r(A.Y,[A.ab,A.a3])
s(A.ac,A.aa)
s(A.aq,A.ay)
r(A.J,[A.bn,A.bo,A.bH,A.c6,A.c8,A.bD,A.bE,A.bB,A.bA,A.bC,A.bx,A.by,A.bz,A.bF,A.cb,A.bV,A.bW,A.bX,A.bY,A.bT,A.bU,A.bS])
r(A.bH,[A.bG,A.a9])
s(A.K,A.A)
s(A.L,A.ab)
s(A.ak,A.K)
r(A.bo,[A.c7,A.bt,A.bQ,A.bw,A.ca,A.c3])
s(A.a0,A.ap)
s(A.aA,A.a0)
s(A.aB,A.aA)
s(A.ao,A.aB)
r(A.ao,[A.b1,A.b2])
s(A.aD,A.bc)
r(A.aO,[A.bk,A.bq])
r(A.aQ,[A.bm,A.bl,A.br])
s(A.aY,A.al)
s(A.bO,A.bP)
r(A.D,[A.as,A.aT])
r(A.bM,[A.a1,A.b6,A.t])
s(A.bZ,A.bn)
t(A.aA,A.z)
t(A.aB,A.aS)})()
var v={G:typeof self!="undefined"?self:globalThis,typeUniverse:{eC:new Map(),tR:{},eT:{},tPV:{},sEA:[]},mangledGlobalNames:{e:"int",b:"double",dc:"num",l:"String",v:"bool",N:"Null",x:"List",d:"Object",M:"Map",i:"JSObject"},mangledNames:{},types:["~()","b(b)","@(@)","~(d?,d?)","v(b)","@(@,l)","@(l)","~(b)","~(w)","v(B)","v(y)","~(t,b,b[b])","~(b,b,b,e[b(b)?])","~(b,b,b,b)","~(b,b)","~(e)","i(l,e)","l(l)","~(l,d?)","~(v)","N(b)","l()","i(w)","i(B)","i(y)"],interceptorsByTag:null,leafTags:null,arrayRti:Symbol("$ti")}
A.ej(v.typeUniverse,JSON.parse('{"b4":"F","a2":"F","E":"F","aW":{"v":[],"p":[]},"ad":{"p":[]},"ai":{"i":[]},"F":{"i":[]},"h":{"x":["1"],"i":[]},"aV":{"au":[]},"bp":{"h":["1"],"x":["1"],"i":[]},"af":{"b":[]},"Z":{"b":[],"e":[],"p":[]},"ae":{"b":[],"p":[]},"a_":{"l":[],"p":[]},"aZ":{"c":[]},"ab":{"Y":["1"]},"aa":{"M":["1","2"]},"ac":{"aa":["1","2"],"M":["1","2"]},"aq":{"c":[]},"aX":{"c":[]},"ba":{"c":[]},"b7":{"c":[]},"K":{"A":["1","2"],"M":["1","2"],"A.V":"2"},"L":{"Y":["1"]},"ak":{"K":["1","2"],"A":["1","2"],"M":["1","2"],"A.V":"2"},"ap":{"i":[]},"a0":{"ah":["1"],"i":[]},"ao":{"z":["e"],"x":["e"],"ah":["e"],"i":[]},"b1":{"z":["e"],"x":["e"],"ah":["e"],"i":[],"p":[],"z.E":"e"},"b2":{"z":["e"],"x":["e"],"ah":["e"],"i":[],"p":[],"z.E":"e"},"bc":{"c":[]},"aD":{"c":[]},"a3":{"Y":["1"]},"A":{"M":["1","2"]},"al":{"c":[]},"aY":{"c":[]},"aM":{"c":[]},"ay":{"c":[]},"D":{"c":[]},"as":{"c":[]},"aT":{"c":[]},"az":{"c":[]},"b9":{"c":[]},"aw":{"c":[]},"aP":{"c":[]},"b3":{"c":[]},"av":{"c":[]},"dL":{"x":["e"]},"dY":{"x":["e"]}}'))
A.ei(v.typeUniverse,JSON.parse('{"ab":1,"aS":1,"b_":1,"a0":1,"aC":1,"aO":2,"aQ":2}'))
var u=(function rtii(){var t=A.aI
return{C:t("c"),Z:t("ft"),n:t("h<w>"),J:t("h<y>"),O:t("h<i>"),c:t("h<B>"),q:t("h<o>"),s:t("h<l>"),b:t("h<@>"),t:t("h<e>"),T:t("ad"),m:t("i"),g:t("E"),p:t("ah<@>"),j:t("x<@>"),f:t("M<@,@>"),P:t("N"),K:t("d"),L:t("fu"),N:t("l"),R:t("p"),o:t("a2"),Q:t("G<w>"),v:t("G<y>"),A:t("G<B>"),y:t("v"),i:t("b"),z:t("@"),S:t("e"),U:t("cB<N>?"),B:t("i?"),X:t("d?"),w:t("l?"),u:t("v?"),I:t("b?"),x:t("e?"),D:t("dc?"),H:t("dc")}})();(function constants(){var t=hunkHelpers.makeConstList
B.H=J.aU.prototype
B.a=J.h.prototype
B.c=J.Z.prototype
B.b=J.af.prototype
B.d=J.a_.prototype
B.K=J.E.prototype
B.L=J.ai.prototype
B.q=J.b4.prototype
B.f=J.a2.prototype
B.x=new A.bm()
B.v=new A.bk()
B.w=new A.bl()
B.h=function getTagFallback(o) {
  var s = Object.prototype.toString.call(o);
  return s.substring(8, s.length - 1);
}
B.y=function() {
  var toStringFunction = Object.prototype.toString;
  function getTag(o) {
    var s = toStringFunction.call(o);
    return s.substring(8, s.length - 1);
  }
  function getUnknownTag(object, tag) {
    if (/^HTML[A-Z].*Element$/.test(tag)) {
      var name = toStringFunction.call(object);
      if (name == "[object Object]") return null;
      return "HTMLElement";
    }
  }
  function getUnknownTagGenericBrowser(object, tag) {
    if (object instanceof HTMLElement) return "HTMLElement";
    return getUnknownTag(object, tag);
  }
  function prototypeForTag(tag) {
    if (typeof window == "undefined") return null;
    if (typeof window[tag] == "undefined") return null;
    var constructor = window[tag];
    if (typeof constructor != "function") return null;
    return constructor.prototype;
  }
  function discriminator(tag) { return null; }
  var isBrowser = typeof HTMLElement == "function";
  return {
    getTag: getTag,
    getUnknownTag: isBrowser ? getUnknownTagGenericBrowser : getUnknownTag,
    prototypeForTag: prototypeForTag,
    discriminator: discriminator };
}
B.D=function(getTagFallback) {
  return function(hooks) {
    if (typeof navigator != "object") return hooks;
    var userAgent = navigator.userAgent;
    if (typeof userAgent != "string") return hooks;
    if (userAgent.indexOf("DumpRenderTree") >= 0) return hooks;
    if (userAgent.indexOf("Chrome") >= 0) {
      function confirm(p) {
        return typeof window == "object" && window[p] && window[p].name == p;
      }
      if (confirm("Window") && confirm("HTMLElement")) return hooks;
    }
    hooks.getTag = getTagFallback;
  };
}
B.z=function(hooks) {
  if (typeof dartExperimentalFixupGetTag != "function") return hooks;
  hooks.getTag = dartExperimentalFixupGetTag(hooks.getTag);
}
B.C=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Firefox") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "GeoGeolocation": "Geolocation",
    "Location": "!Location",
    "WorkerMessageEvent": "MessageEvent",
    "XMLDocument": "!Document"};
  function getTagFirefox(o) {
    var tag = getTag(o);
    return quickMap[tag] || tag;
  }
  hooks.getTag = getTagFirefox;
}
B.B=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Trident/") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "HTMLDDElement": "HTMLElement",
    "HTMLDTElement": "HTMLElement",
    "HTMLPhraseElement": "HTMLElement",
    "Position": "Geoposition"
  };
  function getTagIE(o) {
    var tag = getTag(o);
    var newTag = quickMap[tag];
    if (newTag) return newTag;
    if (tag == "Object") {
      if (window.DataView && (o instanceof window.DataView)) return "DataView";
    }
    return tag;
  }
  function prototypeForTagIE(tag) {
    var constructor = window[tag];
    if (constructor == null) return null;
    return constructor.prototype;
  }
  hooks.getTag = getTagIE;
  hooks.prototypeForTag = prototypeForTagIE;
}
B.A=function(hooks) {
  var getTag = hooks.getTag;
  var prototypeForTag = hooks.prototypeForTag;
  function getTagFixed(o) {
    var tag = getTag(o);
    if (tag == "Document") {
      if (!!o.xmlVersion) return "!Document";
      return "!HTMLDocument";
    }
    return tag;
  }
  function prototypeForTagFixed(tag) {
    if (tag == "Document") return null;
    return prototypeForTag(tag);
  }
  hooks.getTag = getTagFixed;
  hooks.prototypeForTag = prototypeForTagFixed;
}
B.i=function(hooks) { return hooks; }

B.j=new A.bq()
B.E=new A.b3()
B.F=new A.W("no end",null,null)
B.k=new A.W("damaged",null,null)
B.G=new A.W("not a record of these rules",null,null)
B.l=new A.t(0,0,!1,1,"gate")
B.I=new A.t(1.05,2.1,!1,4,"ball")
B.m=new A.t(0,0,!1,0,"can")
B.J=new A.t(1,1.9,!0,3,"crate")
B.e=new A.t(1.4,1.05,!0,2,"low")
B.n=new A.t(1.1,3,!1,6,"blockB")
B.o=new A.t(1.15,3,!1,5,"blockA")
B.M=new A.br(null)
B.N=t([-4.6,-2.3,0,2.3,4.6],A.aI("h<b>"))
B.Q=new A.a1(0,"descent")
B.t=new A.a1(1,"daily")
B.u=new A.a1(2,"trial")
B.p=t([B.Q,B.t,B.u],A.aI("h<a1>"))
B.O=new A.ac([100,8,80,5,60,4,40,3,20,2],A.aI("ac<e,e>"))
B.P=new A.b6(0,"crushed")
B.r=new A.b6(1,"finish")
B.R=A.dh("dL")
B.S=A.dh("dY")})();(function staticFields(){$.bN=null
$.Q=A.k([],A.aI("h<d>"))
$.cF=null
$.cy=null
$.cx=null
$.db=null
$.d7=null
$.df=null
$.c4=null
$.c9=null
$.cp=null})();(function lazyInitializers(){var t=hunkHelpers.lazyFinal
t($,"fs","dk",()=>A.c5("_$dart_dartClosure"))
t($,"fr","bi",()=>A.c5("_$dart_dartClosure_dartJSInterop"))
t($,"fH","dy",()=>A.k([new J.aV()],A.aI("h<au>")))
t($,"fv","dl",()=>A.C(A.bJ({
toString:function(){return"$receiver$"}})))
t($,"fw","dm",()=>A.C(A.bJ({$method$:null,
toString:function(){return"$receiver$"}})))
t($,"fx","dn",()=>A.C(A.bJ(null)))
t($,"fy","dp",()=>A.C(function(){var $argumentsExpr$="$arguments$"
try{null.$method$($argumentsExpr$)}catch(s){return s.message}}()))
t($,"fB","ds",()=>A.C(A.bJ(void 0)))
t($,"fC","dt",()=>A.C(function(){var $argumentsExpr$="$arguments$"
try{(void 0).$method$($argumentsExpr$)}catch(s){return s.message}}()))
t($,"fA","dr",()=>A.C(A.cM(null)))
t($,"fz","dq",()=>A.C(function(){try{null.$method$}catch(s){return s.message}}()))
t($,"fE","dv",()=>A.C(A.cM(void 0)))
t($,"fD","du",()=>A.C(function(){try{(void 0).$method$}catch(s){return s.message}}()))
t($,"fG","dx",()=>new Int8Array(A.eF(A.k([-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-1,-2,-2,-2,-2,-2,62,-2,62,-2,63,52,53,54,55,56,57,58,59,60,61,-2,-2,-2,-1,-2,-2,-2,0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,-2,-2,-2,-2,63,-2,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,-2,-2,-2,-2,-2],u.t))))
t($,"fF","dw",()=>A.dP(0))})();(function nativeSupport(){!function(){var t=function(a){var n={}
n[a]=1
return Object.keys(hunkHelpers.convertToFastObject(n))[0]}
v.getIsolateTag=function(a){return t("___dart_"+a+v.isolateTag)}
var s="___dart_isolate_tags_"
var r=Object[s]||(Object[s]=Object.create(null))
var q="_ZxYxX"
for(var p=0;;p++){var o=t(q+"_"+p+"_")
if(!(o in r)){r[o]=1
v.isolateTag=o
break}}v.dispatchPropertyName=v.getIsolateTag("dispatch_record")}()
hunkHelpers.setOrUpdateInterceptorsByTag({ArrayBufferView:A.ap,Int8Array:A.b1,Uint8Array:A.b2})
hunkHelpers.setOrUpdateLeafTags({ArrayBufferView:false,Int8Array:true,Uint8Array:false})
A.a0.$nativeSuperclassTag="ArrayBufferView"
A.aA.$nativeSuperclassTag="ArrayBufferView"
A.aB.$nativeSuperclassTag="ArrayBufferView"
A.ao.$nativeSuperclassTag="ArrayBufferView"})()
Function.prototype.$0=function(){return this()}
Function.prototype.$1=function(a){return this(a)}
Function.prototype.$2=function(a,b){return this(a,b)}
Function.prototype.$4=function(a,b,c,d){return this(a,b,c,d)}
Function.prototype.$3=function(a,b,c){return this(a,b,c)}
Function.prototype.$5=function(a,b,c,d,e){return this(a,b,c,d,e)}
convertAllToFastObject(w)
convertToFastObject($);(function(a){if(typeof document==="undefined"){a(null)
return}if(typeof document.currentScript!="undefined"){a(document.currentScript)
return}var t=document.scripts
function onLoad(b){for(var r=0;r<t.length;++r){t[r].removeEventListener("load",onLoad,false)}a(b.target)}for(var s=0;s<t.length;++s){t[s].addEventListener("load",onLoad,false)}})(function(a){v.currentScript=a
var t=A.fl
if(typeof dartMainRunner==="function"){dartMainRunner(t,[])}else{t([])}})})()