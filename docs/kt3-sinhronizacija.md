# KT3 · Rad na terenu bez mreže

Izabrana je mobilna aplikacija. Perač na parkingu ili u garaži može ostati bez veze tokom celog pranja, obično od 45 do 120 minuta. Tada mu trebaju poslednji preuzeti poslovi, detalj vozila i adrese i mogućnost da zabeleži početak i kraj. Klijent na istom uređaju, sa svojim nalogom, može da pregleda preuzete zahteve i zabeleži otkazivanje koje čeka potvrdu servera. Za isti zahtev postoje najmanje dva uređaja koja mogu da pošalju suprotne radnje, na primer telefon klijenta i telefon perača. Isti perač može da koristi i dva telefona.

Desktop i veb backoffice koriste server. Dispečer raspodeljuje zajednički posao i mora da vidi svežu zauzetost perača. Zato zakazivanje i dodela ostaju uz mrežu. Mobilni pregled i detalj treba da prikazuju poslednju uspešno preuzetu listu i podatke onog naloga koji je trenutno prijavljen. U lokalnoj bazi ne pravi se raspored za još neučitane zahteve.

## Namera korisnika i pravilo sukoba

- Perač može da započne svoj dodeljeni zahtev i završi svoj započeti zahtev. Klijent može da otkaže svoj zahtev uz postojeće pravilo roka. Server koristi vreme prijema i za rok i za upisano vreme statusa. Uređaj ne može da promeni ishod roka podešavanjem sata. Lokalno vreme u privremenom prikazu zamenjuje serversko posle potvrde.
- Zahtev ima verziju koja raste sa promenom statusa. Operacija nosi verziju na kojoj je nastala. Važi prva dozvoljena izmena koju server sačuva nad tom verzijom. Ako Marko otkaže dok Jovan sprema početak, Jovan dobija poruku da je zahtev u međuvremenu promenjen. Ako Jovan prvi započne, Markovo otkazivanje se odbija.
- Ako oba uređaja istog perača zabeleže isti početak ili završetak sa iste verzije, drugi poziv dobija postojeći rezultat i zadržava se vreme prve radnje. Za otkazivanje istu nameru čine isti klijent i isti razlog. Podudarna namera se priznaje samo u neposredno sledećoj verziji.
- Perač i posle završetka ili otkazivanja može da pročita zahtev koji mu je bio dodeljen. Završeni i otkazani zahtevi ne zauzimaju perača. Oslobađanje dodele i promena na drugog perača i dalje uklanjaju pristup prethodnom peraču.
- Kada perač zabeleži i početak i kraj bez mreže, kraj referencira ključ početka i uzima očekivanu verziju iz privremenog prikaza. Ako početak nije primenjen, kraj se odbija, čak i ako se broj verzije u međuvremenu poklopi.

## HTTP ugovor

Prijavljen korisnik šalje POST na /requests/:id/sync, uz zaglavlje Idempotency-Key. Dart klijent kreira ključ pozivom WashChange.newKey() samo pri dodavanju u red.

| Polje | Značenje |
| --- | --- |
| actorId | Vlasnik reda. Mora da odgovara trenutnoj serverskoj sesiji. Identitet i prava dolaze iz sesije. |
| kind | start, complete ili cancel |
| expectedVersion | Verzija zahteva koju je korisnik video pri unosu |
| reason | Opcioni razlog za cancel, do 300 znakova |
| previousKey | Ključ prethodne još nepotvrđene radnje nad istim zahtevom |
| location | Opciona latitude/longitude tačka pri početku, sa Android uređaja |

Ključ i telo zapamti pri unosu. Isti korisnik, ključ, ruta i JSON telo vraćaju prvobitni HTTP status i telo, uz Idempotent-Replayed. Isti ključ i izmenjeno telo ili ruta vraćaju 422 idempotency_key_reused. Server čuva uspešne i poslovno odbijene operacije u PostgreSQL volumenu bez automatskog brisanja. Stavka važi dok evidencija postoji u bazi. Rezultat i promena zahteva upisuju se u jednoj PostgreSQL transakciji. Serverski kvar poništava oboje.

Opcione koordinate početka čuvaju se u posebnim kolonama, odvojeno od geokodirane adrese. Perač može početi i kada odbije dozvolu ili uređaj nema lokaciju.

## Pravilo ponavljanja

WashSync šalje najstariju spremnu operaciju prijavljenog korisnika. Automatsko slanje pokreće se pozivom start pri otvaranju prijavljenog dela, pa na svakih pet sekundi dok aplikacija radi. Isti sync poziva se pri povratku u prvi plan ili vezi, i posle upisa u red. U toku je najviše jedno slanje po motoru. Pokušaji ne rade dok je aplikacija ugašena. Pri ponovnom pokretanju čitaju se red i vreme narednog pokušaja iz baze.

Prekinuta veza, timeout, 408, 429 ili serverski problem ostavljaju operaciju u redu. Razmak raste na 5, 10, 20, 40 i 80 sekundi i zatim ostaje 80 sekundi. Isti ključ se koristi pri svakom pokušaju. Važeći odgovor o poslovnom odbijanju trajno sklanja stavku iz aktivnog reda i čuva razlog. Odgovor 401 zaustavlja slanje i ostavlja red dok se isti korisnik ponovo ne prijavi. Drugi korisnik ni u jednom trenutku ne šalje prethodne operacije. Stari odgovor ne sme da menja novi prikaz posle promene prijave.

## Povezivanje mobilnog dela

1. U aplikaciji implementirati OfflineRequests i WashChangeQueue na Drift bazi. Watch liste i detalja čita isključivo SQLite. Refresh upisuje serverske podatke u SQLite i menja vreme osveženja tek posle uspešnog upisa.
2. Pri lokalnom unosu pozvati applyWashChange nad trenutnim prikazom, napraviti ključ i u istoj Drift transakciji zapisati privremenu projekciju i operaciju. Sačuvati poslednji potvrđeni zapis odvojeno od projekcije. Za operacije nad istim zahtevom povezati ključeve i verzije.
3. WashSync dobija mrežni changeSender iz AppDependencies. Callback activeSession vraća ID potvrđenog korisnika i generation iz networkSession. Dok je korisnik odjavljen, nema potvrđenu mrežnu prijavu ili je sesija istekla, vraća null. Naredni uspešan /auth/me pokreće slanje. Zatvoriti motor kad se zatvara prijavljeni deo.
4. U confirm jednim upisom obraditi potvrđeni odgovor i ukloniti operaciju. Ako je odgovor ponovljen, HTTP adapter ponovo čita trenutni zahtev. Null označava da zapis više nije ni dostupni detalj tog korisnika, pa ga treba ukloniti iz keša. Ako postoji novija lokalna operacija, ponovo izvesti njenu projekciju iz potvrđenog zapisa.
5. U reject sačuvati razlog, ukloniti privremenu projekciju ili preći na poslednji potvrđeni zapis, pa osvežiti iz servera u prvom mogućem trenutku. Odbijanje treba da bude vidljivo u pregledu/obaveštenjima i posle restarta, do korisničke potvrde. Sve izmene iz reda su ograničene na ownerId stavke. Sačuvati broj pokušaja i najraniji termin narednog pokušaja u retry.
6. Pri offline startu koristiti samo podatke prethodno potvrđenog, još neisteklog naloga i njegov token iz bezbednog skladišta. Pri isteku ili odjavi ukloniti lokalne podatke, prijavu i projekcije. Odjava bez mreže objašnjava da je uređaj odjavljen i da red čeka ponovnu prijavu istog vlasnika. Sačuvati neposlate operacije odvojeno po vlasniku. Proveriti generaciju sesije i pre upisa osveženja koje je počelo pre odjave.
7. Napraviti Android Kotlin plugin za jednokratnu lokaciju. WashLocationReader je zajednički port. Mobilni adapter prevodi rezultat kanala u location ili permissionDenied, unavailable, unsupported. Preko Pigeon-a ili jednog kanala deklarisati komunikaciju na jednom mestu. Aplikacija koristi prijavljenu lokaciju samo pri početku i tada je opciono upisuje u operaciju.

### Kako je povezano

| Tačka | Gde | Šta radi |
| --- | --- | --- |
| 1 | `apps/mobile/lib/data/offline/local_database.dart` | Drift šema: `accounts`, `confirmed_requests`, `projections`, `queued_changes`, `rejected_changes`, `owner_states`. Generisani deo: `dart run build_runner build` iz `apps/mobile`. |
| 1, 2, 4, 5 | `drift_wash_store.dart` (`DriftWashStore`) | Implementira `OfflineRequests` i `WashChangeQueue`. Prikaz je projekcija ako postoji, inače potvrđeni zapis. `enqueue` u jednoj transakciji proverava verziju, vezuje `previousKey`, primenjuje domen i upisuje projekciju i operaciju. `confirm` i `reject` su po jedna transakcija; projekcija se ponovo izvodi iz potvrđenog zapisa i preostalih operacija. Odbijanje se čuva do `acknowledge` i označava vlasnika za osvežavanje. |
| 3 | `field_sync.dart` (`FieldSync`) | Pravi `WashSync` sa `changeSender` iz `AppDependencies`. Okidači: otvaranje prijavljenog dela, svakih 5 s, povratak u prvi plan, povratak veze (`connectivity_plus`), posle upisa u red i posle potvrde prijave. Zatvara se u `dispose` prijavljenog dela. |
| 3, 6 | `offline_auth_repository.dart` | `activeSession` vraća vlasnika i `generation` iz `networkSession` samo za potvrđenu, neisteklu prijavu. Pokretanje bez mreže prihvata samo sačuvan potvrđen nalog koji nije istekao i ima token. Odjava bez mreže briše token i lokalne podatke, a red ostaje vlasniku; ekran prijave to objašnjava. Osvežavanje koje je počelo u drugoj generaciji se ne upisuje. |
| 7 | `plugins/wash_location`, `apps/mobile/lib/data/channel_wash_location.dart` | Jedan kanal `carwash/wash_location`, opisan u `WashLocationChannel`, sa dve metode. `permission` po potrebi traži dozvolu i čeka odluku korisnika bez roka. `read` nikad ne traži dozvolu i jednom čita poziciju (`LocationManagerCompat.getCurrentLocation`, rok 10 s). Vreme provedeno u dijalogu zato ne troši rok lokacije. Adapter prevodi odgovor u `location`, `permissionDenied`, `unavailable` ili `unsupported`. Lokacija se čita samo pri početku pranja i nikad ga ne blokira. |

Ekrani: lista i detalj čitaju lokalnu bazu kroz `FieldRequestsBloc` i `FieldRequestDetailBloc`. Perač ima „Započni pranje“ i „Završi pranje“, a klijent „Otkaži“. Dostupnost dugmadi računa isti domen (`availableWashChanges`). Zahtev koji čeka potvrdu nosi oznaku „Čeka slanje“. Odbijena radnja je vidljiva dok korisnik ne pritisne „U redu“. Bez veze lista ostaje, uz „Bez veze sa serverom. Prikaz od …“. Kreiranje novog zahteva ostaje mrežna radnja. U fake konfiguraciji meni „Simulacija“ ima „Prekini vezu“ i „Vrati vezu“.

## Provere

Za punu demonstraciju uz postojeće README komande koristiti sveže demo podatke. Marko ima dodeljeni zahtev seed-3 sa Jovanom, a Stefan ima zahtev seed-4 u toku. Na svežem seed-u termin za seed-3 je sutra u 11 po poslovnom vremenu. Za naknadnu demonstraciju sukoba kreirati nov zahtev najmanje dva sata unapred, pa dodeliti slobodnog perača. To ostavlja više od sat vremena za KT2 pravilo otkazivanja. Budući da se podaci čuvaju u volumenu, restart servera ne vraća već odigrane radnje.

Testovi servera i zajedničkog motora pokrivaju ponovljeni ključ, sukob, istu nameru, dva konkurentna poziva, istek, prekid i ponovni pokušaj.

Mobilni testovi (`apps/mobile/test`) se pokreću iz `apps/mobile`, jer se tamo gradi nativni `sqlite3`.

- `offline_store_test.dart` pokriva restart nad pravom datotekom baze, lokalni prikaz i odvojen potvrđeni zapis, vezivanje početka i završetka, `confirm` sa novijom operacijom i sa `null`, `reject` i `acknowledge` po vlasniku, `retry`, pokretanje bez mreže samo za potvrđen neistekao nalog, istek i osvežavanje koje je počelo pre odjave.
- `field_work_test.dart` i ostali widget testovi pokrivaju dugmad perača, privremeno stanje bez mreže, ponovni pokušaj posle 5 s, odbijanje na serveru i odjavu bez mreže, posle koje red čeka istog vlasnika.
- `channel_wash_location_test.dart` proverava prevod kanala.

Kotlin deo plugina ima JVM testove: iz `apps/mobile/android` pokrenuti `gradlew :wash_location:testDebugUnitTest`.
