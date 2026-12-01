import {test, before, after} from 'node:test';
import {readFileSync} from 'node:fs';
import {initializeTestEnvironment, assertSucceeds, assertFails} from '@firebase/rules-unit-testing';
import {doc, setDoc, getDoc, updateDoc, deleteDoc, getDocs, collection} from 'firebase/firestore';
let env;
before(async () => { env = await initializeTestEnvironment({projectId: 'demo-estuda', firestore: {host:'127.0.0.1',port:8080,rules:readFileSync(new URL('../firestore.rules',import.meta.url),'utf8')}}); await env.clearFirestore(); });
after(async () => { if(env) { await env.clearFirestore(); await env.cleanup(); } });
test('Alice CRUD permitido; Bob e anônimo negados; ownerId imutável', async () => {
 const alice=env.authenticatedContext('alice').firestore(); const bob=env.authenticatedContext('bob').firestore(); const anon=env.unauthenticatedContext().firestore();
 const path='users/alice/tasks/t1'; const a=doc(alice,path);
 await assertSucceeds(setDoc(a,{title:'Estudar',done:false,ownerId:'alice'}));
 await assertSucceeds(getDoc(a)); await assertSucceeds(getDocs(collection(alice,'users/alice/tasks')));
 await assertFails(getDoc(doc(bob,path))); await assertFails(getDocs(collection(bob,'users/alice/tasks'))); await assertFails(getDoc(doc(anon,path)));
 await assertFails(updateDoc(a,{ownerId:'bob'})); await assertFails(deleteDoc(doc(bob,path)));
 await assertSucceeds(updateDoc(a,{done:true})); await assertSucceeds(deleteDoc(a));
});
