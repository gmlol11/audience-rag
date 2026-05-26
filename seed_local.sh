#!/usr/bin/env bash
set -e

API="http://127.0.0.1:8000"

echo "== Seed segments =="

curl -X POST "$API/segments" -H "Content-Type: application/json" -d '{"code":"promo_experts","name":"Промо-эксперты","short_description":"Покупатели, которые активно ищут скидки и акции, хорошо ориентируются в промо и готовы менять бренды ради выгоды."}'
curl -X POST "$API/segments" -H "Content-Type: application/json" -d '{"code":"modern","name":"Современные","short_description":"Активные городские покупатели, ценящие время и удобство, открыты к новому опыту и современным форматам покупок."}'
curl -X POST "$API/segments" -H "Content-Type: application/json" -d '{"code":"bulk_shoppers","name":"Закупающиеся","short_description":"Покупатели, которые предпочитают закупаться крупно и реже, планируют корзину и следят за общим чеком."}'
curl -X POST "$API/segments" -H "Content-Type: application/json" -d '{"code":"non_family","name":"Не семейные","short_description":"Покупатели без выраженной семейной нагрузки: чаще покупают для себя, ценят удобство и простоту решений."}'
curl -X POST "$API/segments" -H "Content-Type: application/json" -d '{"code":"traditionalists","name":"Традиционалисты","short_description":"Покупатели, которые придерживаются привычных брендов и форматов, ценят стабильность и понятный ассортимент."}'
curl -X POST "$API/segments" -H "Content-Type: application/json" -d '{"code":"comfort_lovers","name":"Любители комфорта","short_description":"Ценят комфорт и удобство: готовы переплатить за экономию времени, сервис и отсутствие стресса при покупках."}'
curl -X POST "$API/segments" -H "Content-Type: application/json" -d '{"code":"practical","name":"Практичные","short_description":"Рациональные покупатели, которые выбирают оптимальное соотношение цены и качества и внимательно относятся к бюджету."}'
curl -X POST "$API/segments" -H "Content-Type: application/json" -d '{"code":"choosy","name":"Разборчивые","short_description":"Бережливые покупатели, тщательно сравнивают товары и ценят качество."}'

echo ""
echo "== Seed knowledge chunks =="

post_chunk () {
  curl -X POST "$API/knowledge-chunks" \
    -H "Content-Type: application/json" \
    -d "$1"
}

post_chunk '{"text":"Для Промо-экспертов покупка — это азарт, поиск выгоды и ощущение находчивости.","category_code":"milk","segment_code":"promo_experts","type":"drivers","source":"GfK Media Profile","year":2025,"tags":["выгода","азарт","психология"]}'
post_chunk '{"text":"Скидки свыше 30% — основной триггер, который побуждает Промо-экспертов покупать молочные продукты.","category_code":"milk","segment_code":"promo_experts","type":"drivers","source":"GfK Media Profile","year":2025,"tags":["скидки","промо"]}'
post_chunk '{"text":"Промо-эксперты активно ищут акции в мобильных приложениях и печатных буклетах, опираясь на них при выборе молочной продукции.","category_code":"milk","segment_code":"promo_experts","type":"drivers","source":"GfK Media Profile","year":2025,"tags":["поиск акций","агрегаторы"]}'
post_chunk '{"text":"Промо-экспертам важно ощущение выгоды при покупке молочной продукции — они готовы потратить время ради лучшего предложения.","category_code":"milk","segment_code":"promo_experts","type":"needs","source":"GfK Media Profile","year":2025,"tags":["выгода","экономия"]}'
post_chunk '{"text":"Промо-эксперты ценят предложения вида «товар дня» или «выгодный набор», включая молочные товары.","category_code":"milk","segment_code":"promo_experts","type":"needs","source":"New Research Table","year":2025,"tags":["товар дня","наборы"]}'
post_chunk '{"text":"Промо-эксперты хотят максимально прозрачной информации о цене: сравнение «до/после скидки» влияет на их выбор молока и йогуртов.","category_code":"milk","segment_code":"promo_experts","type":"needs","source":"New Research Table","year":2025,"tags":["ценообразование","прозрачность"]}'
post_chunk '{"text":"Промо-эксперты склонны к объёмным закупкам молочной продукции по акциям, включая молоко, творог и йогурты.","category_code":"milk","segment_code":"promo_experts","type":"usage","source":"GfK Media Profile","year":2025,"tags":["закупки","bulk"]}'
post_chunk '{"text":"Поведение Промо-экспертов в молочной категории часто импульсивно — выбор определяется текущими акциями.","category_code":"milk","segment_code":"promo_experts","type":"usage","source":"New Research Table","year":2025,"tags":["импульсивность","промо"]}'
post_chunk '{"text":"Промо-эксперты открыты к новым маркам молочной продукции, если предложение выгодно по цене.","category_code":"milk","segment_code":"promo_experts","type":"brand_perception","source":"GfK Media Profile","year":2025,"tags":["новые бренды","лояльность"]}'
post_chunk '{"text":"Для Промо-экспертов бренд не является определяющим фактором в молочной категории — цена имеет ключевое значение.","category_code":"milk","segment_code":"promo_experts","type":"brand_perception","source":"New Research Table","year":2025,"tags":["цена","бренд"]}'
post_chunk '{"text":"Промо-эксперты активно используют мобильные приложения-агрегаторы скидок, что влияет на их выбор молочной продукции.","category_code":"milk","segment_code":"promo_experts","type":"media","source":"GfK Media Profile","year":2025,"tags":["агрегаторы","digital"]}'
post_chunk '{"text":"Для сегмента Промо-эксперты характерна высокая вовлечённость в просмотр рекламных материалов, включая предложения на молочные товары.","category_code":"milk","segment_code":"promo_experts","type":"media","source":"GfK Media Profile","year":2025,"tags":["реклама","вовлечённость"]}'

post_chunk '{"text":"Для сегмента «Современные» время и энергия важнее экономии на цене в молочной категории.","category_code":"milk","segment_code":"modern","type":"drivers","source":"Segment Summary","year":2025,"tags":["время","энергия","ценность"]}'
post_chunk '{"text":"Современные готовы доплачивать за качественные молочные продукты, если это экономит их время и делает покупку удобнее.","category_code":"milk","segment_code":"modern","type":"drivers","source":"Segment Summary","year":2025,"tags":["качество","готовность платить","удобство"]}'
post_chunk '{"text":"Для сегмента «Современные» важны молочные продукты от известных и доверенных брендов, которые снимают необходимость тщательно проверять качество.","category_code":"milk","segment_code":"modern","type":"brand_perception","source":"Segment Summary","year":2025,"tags":["известные бренды","доверие","качество"]}'
post_chunk '{"text":"Современные настороженно относятся к слишком низким ценам в молочной категории и воспринимают их как признак потенциально низкого качества.","category_code":"milk","segment_code":"modern","type":"barriers","source":"Segment Summary","year":2025,"tags":["низкая цена","недоверие","барьер"]}'
post_chunk '{"text":"Современные активно пользуются онлайн-сервисами и маркетплейсами, что влияет и на выбор молочных продуктов, включая доставку и подписки.","category_code":"milk","segment_code":"modern","type":"media","source":"GfK Media Profile","year":2025,"tags":["маркетплейсы","доставка","digital"]}'
post_chunk '{"text":"В молочной категории Современные чаще выбирают продукты, которые вписываются в их ритм жизни: удобная упаковка, понятная польза и возможность взять с собой.","category_code":"milk","segment_code":"modern","type":"usage","source":"Segment Summary","year":2025,"tags":["ритм жизни","on-the-go","упаковка"]}'

post_chunk '{"text":"Разборчивые тщательно изучают состав молочных продуктов и ищут натуральные ингредиенты без лишних добавок.","category_code":"milk","segment_code":"choosy","type":"drivers","source":"Segment Summary","year":2025,"tags":["натуральность","состав","внимательность"]}'
post_chunk '{"text":"Для сегмента «Разборчивые» важны маркировки, подтверждающие натуральное происхождение молочной продукции, например «местный продукт» или отсутствие консервантов.","category_code":"milk","segment_code":"choosy","type":"needs","source":"Segment Summary","year":2025,"tags":["маркировки","натуральность","местный продукт"]}'
post_chunk '{"text":"Разборчивые с недоверием относятся к агрессивной рекламе молочных брендов и не склонны покупать товары только из-за рекламных сообщений.","category_code":"milk","segment_code":"choosy","type":"barriers","source":"GfK Media Profile","year":2025,"tags":["недоверие","реклама","барьер"]}'
post_chunk '{"text":"Разборчивые позитивно воспринимают собственные торговые марки, если они проходят их личный контроль качества и соответствуют ожиданиям по натуральности.","category_code":"milk","segment_code":"choosy","type":"brand_perception","source":"Segment Summary","year":2025,"tags":["СТМ","качество","натуральность"]}'
post_chunk '{"text":"В молочной категории Разборчивые делают выбор медленнее других сегментов, сопоставляя цену, качество и состав перед покупкой.","category_code":"milk","segment_code":"choosy","type":"purchase_behaviour","source":"Segment Summary","year":2025,"tags":["сопоставление","медленное решение","рациональность"]}'
post_chunk '{"text":"Для Разборчивых триггером в молочной категории могут быть дегустации и возможность лично оценить вкус и качество продукта.","category_code":"milk","segment_code":"choosy","type":"drivers","source":"Segment Summary","year":2025,"tags":["дегустации","личный опыт","качество"]}'

post_chunk '{"text":"Закупающиеся предпочитают покупать молочные продукты крупными партиями в гипермаркетах, чтобы закрыть потребности семьи на длительный период.","category_code":"milk","segment_code":"bulk_shoppers","type":"usage","source":"Segment Summary","year":2025,"tags":["крупные закупки","гипермаркеты","семья"]}'
post_chunk '{"text":"Для сегмента «Закупающиеся» важно купить все молочные продукты в одном месте, не разбивая покупки по разным магазинам.","category_code":"milk","segment_code":"bulk_shoppers","type":"needs","source":"Segment Summary","year":2025,"tags":["одна точка","ассортимент","удобство"]}'
post_chunk '{"text":"Закупающиеся готовы платить больше за качественные и более полезные молочные продукты, если они вписываются в образ жизни с фокусом на здоровье.","category_code":"milk","segment_code":"bulk_shoppers","type":"drivers","source":"Segment Summary","year":2025,"tags":["ЗОЖ","качество","готовность платить"]}'
post_chunk '{"text":"Закупающиеся лояльно относятся к рекламе и готовы покупать молочные бренды, которые часто видят в коммуникации.","category_code":"milk","segment_code":"bulk_shoppers","type":"brand_perception","source":"GfK Media Profile","year":2025,"tags":["реклама","лояльность","известные бренды"]}'
post_chunk '{"text":"При выборе молочной продукции Закупающиеся совмещают планирование списка с готовностью взять дополнительные позиции, если видят интересное предложение или новинку.","category_code":"milk","segment_code":"bulk_shoppers","type":"purchase_behaviour","source":"Segment Summary","year":2025,"tags":["планирование","новинки","гибкость"]}'
post_chunk '{"text":"Закупающиеся активно используют маркетплейсы и специализированные сервисы, что может влиять и на закупку молочной продукции в большом объёме.","category_code":"milk","segment_code":"bulk_shoppers","type":"media","source":"GfK Media Profile","year":2025,"tags":["маркетплейсы","онлайн-закупка","bulk"]}'

post_chunk '{"text":"Для сегмента «Не семейные» ключевым фактором в молочной категории является низкая цена и возможность купить продукт недорого.","category_code":"milk","segment_code":"non_family","type":"drivers","source":"Segment Summary","year":2025,"tags":["низкая цена","экономия","бюджетные продукты"]}'
post_chunk '{"text":"Не семейные не склонны к лояльности к молочным брендам и ритейлерам и легко переключаются между марками.","category_code":"milk","segment_code":"non_family","type":"brand_perception","source":"Segment Summary","year":2025,"tags":["нелояльность","смена бренда","гибкость"]}'
post_chunk '{"text":"Не семейные часто принимают спонтанные решения о покупке молочной продукции, исходя из текущей цены и наличия акций.","category_code":"milk","segment_code":"non_family","type":"purchase_behaviour","source":"Segment Summary","year":2025,"tags":["спонтанность","акции","цена"]}'
post_chunk '{"text":"Из-за быстрого ритма жизни Не семейные чаще перекусывают на ходу и могут выбирать молочные продукты формата перекуса.","category_code":"milk","segment_code":"non_family","type":"usage","source":"Segment Summary","year":2025,"tags":["перекус","on-the-go","ритм жизни"]}'
post_chunk '{"text":"Не семейные активно пользуются цифровыми сервисами, социальными сетями и мессенджерами, что влияет на каналы коммуникации для молочных брендов.","category_code":"milk","segment_code":"non_family","type":"media","source":"GfK Media Profile","year":2025,"tags":["digital","соцсети","мессенджеры"]}'
post_chunk '{"text":"В молочной категории Не семейные чаще выбирают бюджетные продукты и не готовы переплачивать за дополнительные свойства.","category_code":"milk","segment_code":"non_family","type":"barriers","source":"Segment Summary","year":2025,"tags":["бюджет","барьер цены","ограничения"]}'

post_chunk '{"text":"Традиционалисты демонстрируют высокую долю потребления сметаны и сливок.","category_code":"milk","segment_code":"traditionalists","type":"usage","source":"New Research Table","year":2025,"tags":["сливки","сметана","традиции"]}'
post_chunk '{"text":"Традиционалисты часто выбирают молоко с более высокой жирностью.","category_code":"milk","segment_code":"traditionalists","type":"needs","source":"New Research Table","year":2025,"tags":["жирность","традиции"]}'
post_chunk '{"text":"Традиционалисты предпочитают классические марки молока, знакомые им по прошлому опыту.","category_code":"milk","segment_code":"traditionalists","type":"brand_perception","source":"New Research Table","year":2025,"tags":["классические марки","опыт"]}'
post_chunk '{"text":"Традиционалисты чаще используют молочную продукцию как часть горячих блюд и гарниров.","category_code":"milk","segment_code":"traditionalists","type":"usage","source":"New Research Table","year":2025,"tags":["традиционные блюда","молочная продукция"]}'

post_chunk '{"text":"Для сегмента «Любители комфорта» при выборе молочной продукции важно, чтобы покупка проходила в спокойной и удобной обстановке в магазине.","category_code":"milk","segment_code":"comfort_lovers","type":"drivers","source":"Segment Summary","year":2025,"tags":["атмосфера","комфорт","магазин"]}'
post_chunk '{"text":"Любители комфорта ценят магазины с продуманной выкладкой молочной категории, когда нужные продукты легко найти без стресса.","category_code":"milk","segment_code":"comfort_lovers","type":"needs","source":"Segment Summary","year":2025,"tags":["выкладка","навигация","удобство"]}'
post_chunk '{"text":"Любители комфорта в целом лояльны к ритейлеру и готовы повторять покупки молочной продукции в том же магазине при стабильном уровне сервиса.","category_code":"milk","segment_code":"comfort_lovers","type":"brand_perception","source":"Segment Summary","year":2025,"tags":["лояльность","ритейлер","повторные покупки"]}'
post_chunk '{"text":"Любители комфорта охотно пробуют новинки в молочной категории, если они подаются как способ сделать повседневное потребление более приятным.","category_code":"milk","segment_code":"comfort_lovers","type":"usage","source":"Segment Summary","year":2025,"tags":["новинки","эмоции","повседневность"]}'
post_chunk '{"text":"Для Любителей комфорта цена молочных продуктов менее критична, чем ощущение удобства и качества обслуживания в точке покупки.","category_code":"milk","segment_code":"comfort_lovers","type":"drivers","source":"Segment Summary","year":2025,"tags":["цена не ключевая","качество сервиса","комфорт"]}'

post_chunk '{"text":"Практичные стремятся купить все нужные молочные продукты в одном ближайшем магазине, чтобы минимизировать время на покупки.","category_code":"milk","segment_code":"practical","type":"drivers","source":"Segment Summary","year":2025,"tags":["один магазин","минимум времени","планирование"]}'
post_chunk '{"text":"Для Практичных важен баланс цены и качества в молочной категории: они готовы немного переплатить, если продукт надежный и экономит время.","category_code":"milk","segment_code":"practical","type":"needs","source":"Segment Summary","year":2025,"tags":["цена и качество","надёжность","экономия времени"]}'
post_chunk '{"text":"Практичные меньше экспериментируют с форматами покупок и предпочитают понятный и стабильный сценарий выбора молочной продукции.","category_code":"milk","segment_code":"practical","type":"purchase_behaviour","source":"Segment Summary","year":2025,"tags":["стабильность","привычка","рутина"]}'
post_chunk '{"text":"При выборе молочных брендов Практичные концентрируются на базовых критериях: срок годности, понятный состав и предсказуемый вкус.","category_code":"milk","segment_code":"practical","type":"brand_perception","source":"Segment Summary","year":2025,"tags":["срок годности","состав","предсказуемость"]}'
post_chunk '{"text":"Практичные не стремятся активно искать промо в молочной категории, но могут воспользоваться выгодным предложением, если оно явно сэкономит бюджет и время.","category_code":"milk","segment_code":"practical","type":"usage","source":"Segment Summary","year":2025,"tags":["промо вторично","экономия бюджета","рациональность"]}'

echo ""
echo "== Done =="
echo "Segments:"
curl "$API/segments"
echo ""
echo "Knowledge chunks count:"
curl "$API/knowledge-chunks"
echo ""