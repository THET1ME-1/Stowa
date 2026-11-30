# Демо-хранилище Stowa на английском для ролика: папки, заметки, фото во вложениях
import pathlib, shutil, sys, datetime

vault = pathlib.Path(sys.argv[1])
images = pathlib.Path(sys.argv[2])
shutil.rmtree(vault, ignore_errors=True)
(vault / 'attachments').mkdir(parents=True)

now = datetime.datetime(2026, 11, 30, 12, 0)

# папка, заголовок, текст, теги, дней назад, картинка, ссылка
notes = [
    ('Recipes', 'Cacio e pepe', 'Pasta, pecorino romano, lots of black pepper. Toast the pepper first, keep a cup of pasta water for the sauce.', ['dinner'], 6, None, None),
    ('Recipes', 'Shakshuka for Sunday', 'Eggs poached in tomato and pepper sauce. Cumin, paprika, a pinch of chili. Serve with bread and feta.', ['breakfast'], 9, None, None),
    ('Recipes', 'Banana bread', '3 ripe bananas, 2 eggs, 250 g flour, butter, brown sugar. Oven 175 °C, 55 minutes.', ['baking'], 16, None, None),
    ('Recipes', 'Raspberry tart', 'Shortcrust, vanilla cream, fresh raspberries on top. Chill for 2 hours before slicing.', ['baking'], 1, 'p102', None),
    ('Recipes', 'Thai green curry', 'Coconut milk, green curry paste, chicken thighs, basil, lime leaves. Rice on the side.', ['dinner'], 30, None, None),
    ('Recipes', 'Overnight oats', 'Oats, milk, yogurt, chia, honey. Mix in a jar the night before, top with berries.', ['breakfast'], 41, None, None),
    ('Travel', 'Santorini, sunset in Oia', 'Get to the castle ruins an hour early. Dinner after at Ammoudi Bay, fresh fish by the water.', ['greece', 'summer'], 120, 'p49', None),
    ('Travel', 'Tuscany road trip', 'Cypress road near San Quirico d’Orcia. Stay in an agriturismo, rent a small car.', ['italy', 'summer'], 140, 'p116', None),
    ('Travel', 'Swiss Alps hike', 'Trail from Zermatt to the Gornergrat, 6 hours. Take the first train back down.', ['hiking'], 160, 'p29', None),
    ('Travel', 'Lighthouse in Brittany', 'Phare du Petit Minou, best at low tide. Crêpes in the village afterwards.', ['france'], 90, 'p58', None),
    ('Travel', 'Old town streets', 'Walk the side streets early in the morning, before the shops open.', ['city'], 75, 'p57', None),
    ('Travel', 'Bangkok tuk-tuk ride', 'Agree on the price before you get in. Night market at Chatuchak on weekends.', ['thailand'], 210, 'p45', None),
    ('Travel', 'Coast near Split', 'Quiet beach past Kašjuni, bring water shoes. Ferry to Brač takes 50 minutes.', ['croatia', 'summer'], 130, 'p16', None),
    ('Reading', 'The Creative Act', 'Rick Rubin. Read a chapter a night, it works better slowly.', ['books'], 11, 'p24', None),
    ('Reading', 'How to take smart notes', 'Write every idea in your own words. Link it to what you already know.', ['books', 'notes'], 25, None, 'https://www.soenkeahrens.de/en/takesmartnotes'),
    ('Reading', 'Paul Graham — How to Do Great Work', 'Curiosity, delight and the desire to do something impressive.', ['essays'], 35, None, 'https://paulgraham.com/greatwork.html'),
    ('Ideas', 'App idea — plant reminders', 'Photo of the plant, the app guesses the watering schedule. Weekly digest on Sunday.', ['product'], 13, None, None),
    ('Ideas', 'Desk setup', 'Move the lamp left, cable tray under the desk, one monitor arm.', ['home'], 5, 'p60', None),
    ('Ideas', 'Birthday gift for Sam', 'Turntable or a good pair of headphones. Check the vinyl shop on Main St.', ['gifts'], 7, 'p39', None),
    ('Ideas', 'Weekend project — bike', 'Fix the rear brake, new chain, green paint looks great as is.', ['home'], 10, 'p76', None),
    ('Shopping', 'Groceries', '- [ ] eggs\n- [ ] pecorino\n- [ ] bananas\n- [ ] coffee beans\n- [x] milk', [], 2, None, None),
    ('Shopping', 'Coffee beans to try', 'Ethiopia Yirgacheffe, light roast. Colombian Huila for the moka pot.', ['coffee'], 3, 'p63', None),
    ('Shopping', 'Winter jacket', 'Down, hooded, under $200. Check the sale on Friday.', [], 14, None, None),
    ('Work', 'Q4 planning', 'Three goals: ship the web version, cut onboarding to one screen, start the newsletter.', ['planning'], 8, None, None),
    ('Work', 'Design review notes', 'Bigger search line. Fewer colors. Move settings into one screen.', ['meetings'], 4, None, None),
    ('Work', 'Cafe to work from', 'Big wooden tables, quiet before 11, good flat white.', ['places'], 12, 'p42', None),
    ('Personal', 'Call grandma on Sunday', 'Ask about the garden and her trip to the sea. Call after lunch.', ['family'], 15, None, None),
    ('Personal', 'Mom’s birthday dinner', 'Book a table for six, call the restaurant on Monday. Flowers from the market.', ['family'], 17, None, None),
    ('Personal', 'Dentist', 'Checkup at Smile Clinic, bring the insurance card.', [], 19, None, None),
]

for folder, title, body, tags, days, image, url in notes:
    created = (now - datetime.timedelta(days=days, hours=days % 7, minutes=days * 7 % 60)).strftime('%Y-%m-%dT%H:%M:%S+02:00')
    head = [f'created: {created}', f'updated: {created}']
    if image:
        head.append('kind: image')
    if tags:
        head.append('tags:')
        head += [f'  - {tag}' for tag in tags]
    if url:
        head.append(f'url: {url}')
    text = '---\n' + '\n'.join(head) + '\n---\n' + body + '\n'
    if image:
        shutil.copy(images / f'{image}.webp', vault / 'attachments' / f'{image}.webp')
        text += f'\n![[attachments/{image}.webp]]\n'
    (vault / folder).mkdir(exist_ok=True)
    (vault / folder / f'{title}.md').write_text(text)

print(len(notes), 'заметок')
