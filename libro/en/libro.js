(function(){
var es=document.documentElement.lang.slice(0,2)==='es';
function guardar(v){try{localStorage.setItem('lenguaje',v)}catch(e){}}
function leer(){try{return localStorage.getItem('lenguaje')||'R'}catch(e){return 'R'}}
function elegir(v){document.querySelectorAll('.tabs').forEach(function(t){
  t.querySelectorAll('.tab').forEach(function(p){p.hidden=p.dataset.lang!==v});
  t.querySelectorAll('.tabbar button').forEach(function(b){b.setAttribute('aria-selected',b.textContent===v)})});
  var e=v==='Python'?'py':'r';document.querySelectorAll('.page-inner img').forEach(function(i){
    var s=i.getAttribute('src')||'',n=s.replace(/-(r|py)\.png$/,'-'+e+'.png');if(n!==s)i.setAttribute('src',n)})}
function pestanas(){document.querySelectorAll('.tabs').forEach(function(t){
  if(t.querySelector('.tabbar'))return;
  var bar=document.createElement('div');bar.className='tabbar';bar.setAttribute('role','tablist');
  t.querySelectorAll('.tab').forEach(function(p){var b=document.createElement('button');b.type='button';b.setAttribute('role','tab');b.textContent=p.dataset.lang;
    b.addEventListener('click',function(){var y=t.getBoundingClientRect().top;elegir(b.textContent);guardar(b.textContent);
      var c=document.querySelector('.body-inner');if(c)c.scrollTop+=t.getBoundingClientRect().top-y;});bar.appendChild(b)});
  t.insertBefore(bar,t.firstChild)});elegir(leer())}
function idioma(){var h=document.querySelector('.book-header');if(!h||h.querySelector('.idioma'))return;
  var a=document.createElement('a');a.className='btn pull-right idioma';a.textContent=es?'English':'Español';
  var f=location.pathname.split('/').pop()||'index.html';if(!/\.html$/.test(f))f='index.html';
  a.href=(es?'../en/':'../es/')+f;h.insertBefore(a,h.firstChild)}
function cdf(x){var t=1/(1+.2316419*Math.abs(x)),d=.3989423*Math.exp(-x*x/2);
  var p=d*t*(.3193815+t*(-.3565638+t*(1.781478+t*(-1.821256+t*1.330274))));return x>0?1-p:p}
function abanico(){document.querySelectorAll('.abanico-vivo').forEach(function(c){
  if(c.children.length)return;
  var obs=[2.8,2.4,2.8,4.0,3.9,4.3,3.5,4.1,4.1,4.5,4.8],cen=[4.8,5.0];
  for(var i=0;i<=11;i++)cen.push(5-1.4*i/11);for(i=1;i<=8;i++)cen.push(3.6-.6*i/8);while(cen.length<26)cen.push(3);
  var n=function(v,d){v=v.toFixed(d);return es?v.replace('.',','):v};
  c.innerHTML='<label for="sig">'+(es?'Error típico a doce meses: ':'Typical twelve-month error: ')+'<output></output></label><input id="sig" type="range" min="0.3" max="2.5" step="0.02" value="0.94"><svg viewBox="0 0 700 300" role="img" aria-label="'+(es?'Abanico de inflación':'Inflation fan chart')+'"></svg><p class="res"></p>';
  var inp=c.querySelector('input'),svg=c.querySelector('svg');
  function X(m){return 34+m*(650/35)}function Y(v){return 270-(v+2)*(250/12)}
  function dib(){var s=+inp.value,o='';
    c.querySelector('output').textContent=n(s,2)+(es?' puntos':' points');
    [-2,0,2,4,6,8,10].forEach(function(v){o+='<line x1="34" x2="690" y1="'+Y(v)+'" y2="'+Y(v)+'" stroke="#e6e6e6"/><text x="26" y="'+(Y(v)+4)+'" text-anchor="end" font-size="12" fill="#666">'+v+'</text>'});
    [[1.645,'#d3e5fa'],[.954,'#a8cbf4'],[.426,'#7bb0ed']].forEach(function(b){var up=[],dn=[];
      cen.forEach(function(v,h){var d=b[0]*s*Math.min(1,Math.sqrt(h/12));up.push(X(10+h)+','+Y(v+d));dn.unshift(X(10+h)+','+Y(v-d))});
      o+='<polygon points="'+up.concat(dn).join(' ')+'" fill="'+b[1]+'"/>'});
    o+='<line x1="34" x2="690" y1="'+Y(3)+'" y2="'+Y(3)+'" stroke="#666" stroke-dasharray="5 4"/><text x="38" y="'+(Y(3)+38)+'" font-size="12" fill="#666">'+(es?'Meta: 3%':'Target: 3%')+'</text>';
    o+='<polyline fill="none" stroke="#191919" stroke-width="2.5" points="'+obs.map(function(v,m){return X(m)+','+Y(v)}).join(' ')+'"/>';
    o+='<polyline fill="none" stroke="#12519b" stroke-width="2.5" points="'+cen.map(function(v,h){return X(10+h)+','+Y(v)}).join(' ')+'"/>';
    [[0,'2026'],[12,'2027'],[24,'2028']].forEach(function(a){o+='<text x="'+X(a[0])+'" y="292" font-size="12" fill="#666">'+a[1]+'</text>'});
    svg.innerHTML=o;var p=100*(1-cdf((4-3.6)/s));
    c.querySelector('.res').textContent=es?'Probabilidad de inflación sobre 4% en diciembre de 2027: '+n(p,0)+'%. Intervalo de 90%: '+n(3.6-1.645*s,1)+' a '+n(3.6+1.645*s,1)+'%.':'Probability of inflation above 4% in December 2027: '+n(p,0)+'%. 90% interval: '+n(3.6-1.645*s,1)+' to '+n(3.6+1.645*s,1)+'%.'}
  inp.addEventListener('input',dib);dib()})}
function argumento(){document.querySelectorAll('.argumento-vivo').forEach(function(c){
  if(c.children.length)return;
  var T=[['Colo Colo',65],['Universidad de Chile',57],['Universidad Católica',55],['Everton',44],['Coquimbo Unido',44],['Deportes Limache',43],['Deportes La Serena',42],['Ñublense',42],['Deportes Concepción',39],['Palestino',38],['Huachipato',38],["O'Higgins",35],['Audax Italiano',34],['Cobresal',33],['Unión La Calera',33],['Universidad de Concepción',26]];
  var Q=es?[['¿Quién ganó?','Colo Colo fue campeón con 8 puntos de ventaja',[0]],['¿Fue parejo?','Doce equipos terminaron separados por solo 11 puntos',[3,4,5,6,7,8,9,10,11,12,13,14]],['¿Quién descendió?','Unión La Calera descendió con los mismos puntos que Cobresal',[13,14]],['Sin pregunta','Puntos por equipo, Liga de Primera 2026',[]]]
  :[['Who won?','Colo Colo took the title by 8 points',[0]],['Was it close?','Twelve teams finished within just 11 points of each other',[3,4,5,6,7,8,9,10,11,12,13,14]],['Who went down?','Unión La Calera went down on the same points as Cobresal',[13,14]],['No question','Points by team, Liga de Primera 2026',[]]];
  c.innerHTML='<div class="preguntas"></div><p class="titular" aria-live="polite"></p><div class="filas"></div>';
  var P=c.querySelector('.preguntas'),F=c.querySelector('.filas');
  T.forEach(function(t){var d=document.createElement('div');d.className='fila';d.innerHTML='<span></span><i><b></b></i><em></em>';d.children[0].textContent=t[0];d.querySelector('b').style.width=t[1]/65*100+'%';d.children[2].textContent=t[1];F.appendChild(d)});
  function ver(k){c.querySelector('.titular').textContent=Q[k][1];
    [].forEach.call(P.children,function(b,j){b.setAttribute('aria-pressed',j===k)});
    [].forEach.call(F.children,function(d,j){d.classList.toggle('on',Q[k][2].indexOf(j)>=0)})}
  Q.forEach(function(q,k){var b=document.createElement('button');b.type='button';b.textContent=q[0];b.addEventListener('click',function(){ver(k)});P.appendChild(b)});ver(3)})}
function ojo(){document.querySelectorAll('.ojo-vivo').forEach(function(c){
  if(c.children.length)return;
  var N=es?{barra:'Barras',circulo:'Círculos',angulo:'Ángulos'}:{barra:'Bars',circulo:'Circles',angulo:'Angles'};
  var S,k,err;
  c.innerHTML='<p class="paso" aria-live="polite"></p><svg viewBox="0 0 400 200" role="img" aria-label="'+(es?'Dos formas para comparar':'Two shapes to compare')+'"></svg><div class="resp"><label for="est"></label><input id="est" type="range" min="5" max="100" step="1" value="50"><button type="button"></button></div><div class="fin"></div>';
  var q=function(s){return c.querySelector(s)},inp=q('input');
  function mezclar(a){for(var i=a.length-1;i>0;i--){var j=Math.floor(Math.random()*(i+1)),t=a[i];a[i]=a[j];a[j]=t}return a}
  function empezar(){S=mezclar(['barra','barra','barra','circulo','circulo','circulo','angulo','angulo','angulo']).map(function(t){return{t:t,p:20+Math.floor(Math.random()*66),izq:Math.random()<.5,g:Math.random()*360,h:Math.random()*360}});
    k=0;err={barra:[],circulo:[],angulo:[]};q('.fin').textContent='';q('svg').style.display=q('.resp').style.display='';ver()}
  function forma(t,v,x,giro){
    if(t==='barra')return '<rect x="'+(x-28)+'" y="'+(185-170*v)+'" width="56" height="'+170*v+'" fill="#257de0"/>';
    if(t==='circulo')return '<circle cx="'+x+'" cy="100" r="'+80*Math.sqrt(v)+'" fill="#257de0"/>';
    var a=giro*Math.PI/180,b=a+v*2.4,r=85,f=function(z){return (x+r*Math.cos(z)).toFixed(1)+' '+(100+r*Math.sin(z)).toFixed(1)};
    return '<path d="M'+x+' 100L'+f(a)+'A'+r+' '+r+' 0 0 1 '+f(b)+'Z" fill="#257de0"/>'}
  function rot(){q('label').textContent=(es?'La chica es ':'The small one is ')+inp.value+(es?'% de la grande':'% of the large one')}
  function ver(){var s=S[k];q('.paso').textContent=(k+1)+(es?' de 9. ¿Qué porcentaje de la grande es la chica?':' of 9. What percentage of the large one is the small one?');
    q('svg').innerHTML=forma(s.t,s.izq?1:s.p/100,105,s.g)+forma(s.t,s.izq?s.p/100:1,295,s.h);inp.value=50;rot();q('button').textContent=es?'Responder':'Answer'}
  function fin(){q('svg').style.display=q('.resp').style.display='none';q('.paso').textContent=es?'Tu error promedio, en puntos':'Your average error, in points';
    var F=q('.fin'),m=Object.keys(N).map(function(t){return[t,err[t].reduce(function(a,b){return a+b},0)/3]}),mx=Math.max(1,m[0][1],m[1][1],m[2][1]);
    m.forEach(function(x){var d=document.createElement('div');d.className='fila on';d.innerHTML='<span></span><i><b></b></i><em></em>';d.children[0].textContent=N[x[0]];d.querySelector('b').style.width=100*x[1]/mx+'%';var v=x[1].toFixed(1);d.children[2].textContent=es?v.replace('.',','):v;F.appendChild(d)});
    var p=document.createElement('p');p.textContent=es?'Son solo tres intentos por tipo, así que el azar pesa. Tus respuestas no salen de esta página.':'That is only three tries per type, so luck matters. Your answers never leave this page.';F.appendChild(p);
    var b=document.createElement('button');b.type='button';b.textContent=es?'Otra vez':'Try again';b.addEventListener('click',empezar);F.appendChild(b)}
  inp.addEventListener('input',rot);
  q('.resp button').addEventListener('click',function(){err[S[k].t].push(Math.abs(+inp.value-S[k].p));k++;if(k<9)ver();else fin()});
  empezar()})}
function forma(){document.querySelectorAll('.forma-vivo').forEach(function(c){
  if(c.children.length)return;
  var b='img/'+(es?'cap03-':'ch03-');
  var Q=es?[['¿Cuánto es?','','Un número','Una sola cifra no necesita gráfico. Escríbela grande y di qué mide: las mujeres ocupadas ganaron en promedio 21,7% menos que los hombres en 2025.'],['¿Cómo cambió?','serie','Línea','El tiempo va de izquierda a derecha y la línea une valores que se siguen.'],['¿Dónde es mayor?','orden','Puntos o barras, en orden','Ordena por el dato que responde la pregunta, no por el alfabeto.'],['¿Cómo se reparte?','distribucion','Histograma','Muestra a todos, también a quienes están lejos del promedio.'],['¿De qué se compone?','partes','Barra apilada al 100%','Pocas partes, en el mismo orden, con la importante pegada al borde.']]
  :[['How much is it?','','A number','A single figure needs no chart. Write it large and say what it measures: employed women earned 21.7% less than men on average in 2025.'],['How did it change?','serie','Line','Time runs from left to right and the line joins values that follow one another.'],['Where is it largest?','orden','Dots or bars, in order','Sort by the figure that answers the question, not by the alphabet.'],['How is it spread?','distribucion','Histogram','It shows everyone, including those far from the average.'],['What is it made of?','partes','100% stacked bar','Few parts, in the same order, with the important one against the edge.']];
  c.innerHTML='<div class="preguntas"></div><p class="titular" aria-live="polite"></p><p class="por"></p><div class="cifra">'+(es?'-21,7%':'-21.7%')+'</div><img alt="">';
  var P=c.querySelector('.preguntas'),I=c.querySelector('img');
  function ver(k){[].forEach.call(P.children,function(x,j){x.setAttribute('aria-pressed',j===k)});
    c.querySelector('.titular').textContent=Q[k][2];c.querySelector('.por').textContent=Q[k][3];
    c.querySelector('.cifra').hidden=!!Q[k][1];I.hidden=!Q[k][1];if(Q[k][1]){I.src=b+Q[k][1]+'-r.png';I.alt=Q[k][2]}}
  Q.forEach(function(q,k){var x=document.createElement('button');x.type='button';x.textContent=q[0];x.addEventListener('click',function(){ver(k)});P.appendChild(x)});ver(0)})}
function cargar(u,s){return new Promise(function(si,no){var e=document.createElement('script');e.src=u;e.onload=si;e.onerror=no;document.head.appendChild(e)})}
function interactivas(){var L=[].slice.call(document.querySelectorAll('.interactiva:not(.lista)'));if(!L.length)return;
  L.forEach(function(d){d.classList.add('lista')});
  var p=window.Plotly?Promise.resolve():cargar('../libs/plotly-geo.min.js').then(function(){return cargar('../libs/mundo.js')});
  p.then(function(){return Promise.all(L.map(function(d){var n=d.getAttribute('data-fig');
    return cargar('img/'+n+'.js').then(function(){var g=window.FIGURAS[n],x=document.createElement('div');x.className='lienzo';
      d.insertBefore(x,d.firstChild);d.classList.add('viva');
      return Plotly.newPlot(x,g.data,Object.assign({autosize:true,font:{family:getComputedStyle(d).fontFamily,color:'#191919',size:12}},g.layout),{responsive:true,displayModeBar:false,scrollZoom:false})})}))})
  .catch(function(e){L.forEach(function(d){d.classList.remove('viva')})})}
function todo(){interactivas();pestanas();idioma();abanico();argumento();ojo();forma()}
document.addEventListener('DOMContentLoaded',todo);
if(window.gitbook)gitbook.events.bind('page.change',todo);
})();
