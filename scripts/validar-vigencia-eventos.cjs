/* eslint-disable @typescript-eslint/no-require-imports -- Fechas y PostgreSQL aislados, sin cuentas reales. */
const fs=require('fs'),vm=require('vm'),assert=require('node:assert/strict'),ts=require('typescript');
function cargar(p,deps={}){const exports={};vm.runInNewContext(ts.transpileModule(fs.readFileSync(p,'utf8'),{compilerOptions:{module:ts.ModuleKind.CommonJS,target:ts.ScriptTarget.ES2022}}).outputText,{exports,require:n=>deps[n]||require(n),Date});return exports;}
(async()=>{
const {eventoFinalizado}=cargar('lib/eventos/format.ts');const ahora=Date.now;Date.now=()=>Date.parse('2026-12-02T16:00:00-04:00');
try{for(const fin of ['2026-12-02T19:00:00-04:00','2026-12-03T02:00:00-04:00',null,undefined])assert.equal(eventoFinalizado(fin),false);for(const fin of ['2026-12-02T16:00:00-04:00','2026-12-02T15:59:59-04:00'])assert.equal(eventoFinalizado(fin),true);
const {esProximo}=cargar('lib/compras/format.ts',{'../eventos/format':cargar('lib/eventos/format.ts')});assert.equal(esProximo({evento:{fecha_evento:'2026-12-02T09:00:00-04:00',fecha_fin:'2026-12-02T19:00:00-04:00'}}),true);
}finally{Date.now=ahora}
console.log('PASS: fin 19:00 sigue activo a las 16:00; fin 16:00 finaliza a esa hora; medianoche y eventos sin cierre; Mis Compras usa el cierre.');
const {PGlite}=require(process.env.QPASS_PGLITE_MODULE);const {preparar,clave}=require('./validar-devb-saldos.cjs'),{usuario}=require('./devd-catalogo-fixture.cjs');const db=new PGlite();const q=async(s,a)=>(await db.query(s,a)).rows[0];
try{await preparar(db);await db.exec("create function storage.foldername(text) returns text[] language sql as $$select string_to_array($1,'/')$$");
for(const f of ['202611180001_pago_qr_y_roles.sql','202611300001_renovar_vencimiento_qr.sql','202612020002_eventos_hasta_fecha_fin.sql','202612020002_eventos_hasta_fecha_fin.sql'])await db.exec(fs.readFileSync('supabase/migrations/'+f,'utf8').replace(/^\uFEFF/,''));
await db.query('insert into auth.users values($1,$2,$3)',[usuario(7),'cliente-nuevo@test.local',{nombre:'Cuenta nueva',carnet_identidad:'700'}]);
const as=()=>db.exec(`reset role;set test.uid='${usuario(7)}';set role authenticated`);
await db.exec("update eventos set fecha_evento=now()-interval '2 hours',fecha_fin=now()+interval '3 hours' where id=1");await as();const lineas=JSON.stringify([{tipo_ticket_id:'1',cantidad:1}]);const reserva=(await q("select preparar_pago_entrada_qr($1,'1',$2,null) r",[clave(801),lineas])).r;assert.equal(reserva.estado,'pendiente');assert.ok(Date.parse(reserva.venceEn)>Date.now());
await db.exec('reset role');const hash='f'.repeat(64),ruta=`${usuario(7)}/${reserva.id}/${hash}.png`;await db.query("insert into storage.objects(bucket_id,name) values('comprobantes-pago',$1)",[ruta]);await db.exec('set role service_role');const pago=(await q('select confirmar_pago_entrada_qr($1,$2,$3,$4,null) r',[reserva.id,usuario(7),hash,ruta])).r;assert.equal(pago.estado,'confirmado');
await db.exec("reset role;update eventos set fecha_evento=now()-interval '7 hours',fecha_fin=now()+interval '1 hour' where id=1");await as();assert.equal((await q("select preparar_pago_entrada_qr($1,'1',$2,null) r",[clave(802),lineas])).r.estado,'pendiente');
await db.exec("reset role;update eventos set fecha_fin=now() where id=1");await as();await assert.rejects(()=>q("select preparar_pago_entrada_qr($1,'1',$2,null) r",[clave(803),lineas]),/EVENTO_NO_DISPONIBLE/);
await db.exec('reset role;set role service_role');await assert.rejects(()=>q('select confirmar_pago_entrada_qr($1,$2,$3,$4,null) r',[clave(802),usuario(7),hash,ruta]),/EVENTO_NO_DISPONIBLE/);
console.log('PASS SQL: cliente nuevo compra durante el evento; cambio de cronograma conserva disponibilidad; reserva y confirmacion bloqueadas al cierre; migracion idempotente.');
}finally{await db.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
