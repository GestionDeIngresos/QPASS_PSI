/* eslint-disable @typescript-eslint/no-require-imports -- Pruebas locales sin cuentas ni pagos reales. */
const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict'),ts=require('typescript'),sharp=require('sharp'),{jsPDF}=require('jspdf');
function cargar(file,deps={}) {
 const exports={};vm.runInNewContext(ts.transpileModule(fs.readFileSync(file,'utf8'),{compilerOptions:{module:ts.ModuleKind.CommonJS,target:ts.ScriptTarget.ES2022,esModuleInterop:true}}).outputText,
 {exports,require:n=>n in deps?deps[n]:require(n),process:{env:{SUPABASE_SERVICE_ROLE_KEY:'fixture'}},File,FormData,Buffer,Uint8Array,Date,console});return exports;
}
async function main(){
 const cfg=cargar('lib/pagos/config.ts');
 const {validarArchivoComprobante:validar}=cargar('lib/pagos/archivo.ts',{'server-only':{},'./config':cfg});
 const png=await sharp({create:{width:100,height:100,channels:3,background:'#553366'}}).png().toBuffer();
 const foto=new File([png],'adjunto.png',{type:'image/png'});
 const r=await validar(foto);assert.equal(r.extension,'png');assert.match(r.sha256,/^[a-f0-9]{64}$/);
 const pdf=new jsPDF();pdf.text('Adjunto de prueba sin datos bancarios',10,20);
 assert.equal((await validar(new File([pdf.output('arraybuffer')],'adjunto.pdf',{type:'application/pdf'}))).extension,'pdf');
 pdf.addPage();pdf.addPage();pdf.addPage();
 await assert.rejects(()=>validar(new File([pdf.output('arraybuffer')],'largo.pdf')),/3 p/);
 for(const f of [new File([],'vacio.png'),new File(['archivo de texto'],'falso.png',{type:'image/png'}),new File(['%PDF-no valido'],'roto.pdf'),new File([new Uint8Array(5242881)],'grande.png')])await assert.rejects(()=>validar(f));
 console.log('PASS: imagen y PDF sin nombre ni monto aceptados; vacios, archivos disfrazados, corruptos, exceso de paginas y tamano rechazados.');
 const pago={id:'20000000-0000-0000-0000-000000000001',estado:'pendiente',total:10.7,venceEn:new Date(Date.now()+1800000).toISOString(),compraId:null};
 let rol='cliente',activo=true,confirmaciones=0,subidas=0,qr=true;
 const sesion={user:{id:'00000000-0000-0000-0000-000000000007'},get perfil(){return{rol,activo}},supabase:{rpc:async()=>({data:pago,error:null})}};
 const actions=cargar('lib/pagos/actions.ts',{'next/cache':{revalidatePath(){}},'@/lib/auth/sesion':{obtenerSesionActual:async()=>sesion},
 '@/lib/supabase/admin':{createAdminClient:()=>({storage:{from:()=>({upload:async()=>{subidas++;return{error:null}}})},rpc:async(n,args)=>{assert.equal(args.p_comprador,sesion.user.id);assert.equal(args.p_referencia,null);assert.equal(args.p_sha256,r.sha256);confirmaciones++;return{data:{...pago,estado:'confirmado',compraId:'7'},error:null}}})},
 './archivo':{validarArchivoComprobante:validar},'./config':{qrVigente:()=>qr}});
 const form=f=>{const x=new FormData();x.set('pagoId',pago.id);if(f)x.set('comprobante',f);return x};
 assert.equal((await actions.confirmarCompra(form())).ok,false);assert.equal(confirmaciones,0);
 assert.equal((await actions.confirmarCompra(form(new File(['no es imagen'],'falso.png')))).ok,false);assert.equal(confirmaciones,0);
 assert.equal((await actions.confirmarCompra(form(foto))).ok,true);assert.equal(confirmaciones,1);assert.equal(subidas,1);
 pago.estado='confirmado';pago.compraId='7';assert.equal((await actions.confirmarCompra(form(foto))).ok,true);assert.equal(confirmaciones,1);
 pago.estado='cancelado';assert.equal((await actions.confirmarCompra(form(foto))).ok,false);pago.estado='pendiente';
 for(const r of ['admin','organizador','supervisor','recargador','negocio','ayudante','devolucion']){rol=r;assert.equal((await actions.confirmarCompra(form(foto))).ok,false)}
 rol='cliente';activo=false;assert.equal((await actions.confirmarCompra(form(foto))).ok,false);activo=true;
 qr=false;assert.equal((await actions.confirmarCompra(form(foto))).ok,false);qr=true;
 pago.venceEn='2020-01-01';assert.equal((await actions.confirmarCompra(form(foto))).ok,false);assert.equal(confirmaciones,1);
 console.log('PASS: adjunto obligatorio en servidor, emision con archivo sin datos bancarios, reintento sin duplicados, roles ajenos/cancelacion/expiracion bloqueados.');
}
main().catch(e=>{console.error(e);process.exitCode=1});
