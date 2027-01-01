-- Starter data copied from the Flutter app's demo content (lib/core/mock/mock_data.dart).
-- ILLUSTRATIVE ONLY: rows marked is_demo / 'demo' are NOT real places or events in Sibu.
-- Replace with real data through the admin endpoints before a real launch.
-- Safe to run more than once (ON CONFLICT DO NOTHING).

INSERT INTO waste_categories (id, name, description, icon_key, colour_key, sort_order) VALUES
  ('paper',     'Paper & cardboard', 'Newspapers, magazines, boxes and clean paper packaging.',        'paper',     'powder',    1),
  ('plastic',   'Plastic',           'Bottles, containers and packaging made of plastic.',             'plastic',   'butter',    2),
  ('glass',     'Glass',             'Glass bottles and jars.',                                        'glass',     'softGreen', 3),
  ('metal',     'Metal',             'Aluminium and steel cans, tins and metal lids.',                 'metal',     'steel',     4),
  ('ewaste',    'Electronic waste',  'Phones, chargers, cables and small electronics.',                'ewaste',    'lavender',  5),
  ('organic',   'Organic waste',     'Food scraps and garden waste.',                                  'organic',   'olive',     6),
  ('hazardous', 'Hazardous waste',   'Batteries, bulbs, oils and chemicals needing special handling.', 'hazardous', 'peach',     7),
  ('textiles',  'Textiles',          'Clothes, fabric and linen.',                                     'textiles',  'rose',      8),
  ('general',   'General waste',     'Items that cannot be recycled or composted.',                    'general',   'grey',      9)
ON CONFLICT (id) DO NOTHING;

INSERT INTO waste_items (id, name, category_id, description, disposal_status, disposal_instructions, preparation_steps, warnings, source) VALUES
  ('w1', 'Plastic water bottle', 'plastic', 'Single-use PET drinking bottles.', 'conditional',
   ARRAY['Take it to a recycling point that accepts plastic bottles.', 'Place it in the plastics bin, not in general waste.', 'Keep bottles separate from food waste.'],
   ARRAY['Empty any remaining liquid.', 'Clean the container if it is dirty.', 'Check local collection requirements.', 'Take it to an appropriate recycling point.'],
   ARRAY[]::text[], 'Demo content — illustrative, pending verification against local practices.'),
  ('w2', 'Newspaper', 'paper', 'Used newspapers and clean paper sheets.', 'recyclable',
   ARRAY['Place in the paper recycling bin.', 'Bundle loose sheets so they do not blow away.'],
   ARRAY['Remove plastic wrapping or rubber bands.', 'Keep paper dry and free of food stains.'],
   ARRAY['Wet or greasy paper is usually not accepted for recycling.'], 'Demo content — illustrative, pending verification against local practices.'),
  ('w3', 'Cardboard box', 'paper', 'Delivery boxes and cardboard packaging.', 'recyclable',
   ARRAY['Place flattened cardboard in the paper recycling bin.', 'Take large amounts to a centre that accepts cardboard.'],
   ARRAY['Remove tape, labels and staples where possible.', 'Flatten the box.', 'Keep it dry.'],
   ARRAY['Greasy pizza boxes may need to go in general waste.'], 'Demo content — illustrative, pending verification against local practices.'),
  ('w4', 'Aluminium can', 'metal', 'Drink cans made of aluminium.', 'recyclable',
   ARRAY['Place in the metal recycling bin.', 'Take larger quantities to a centre that accepts metal.'],
   ARRAY['Empty the can.', 'Rinse quickly if sticky.', 'Crush only if your centre asks you to.'],
   ARRAY[]::text[], 'Demo content — illustrative, pending verification against local practices.'),
  ('w5', 'Glass jar', 'glass', 'Food and drink jars and bottles made of glass.', 'conditional',
   ARRAY['Take it to a recycling point that accepts glass.', 'Do not mix with ceramics, mirrors or window glass.'],
   ARRAY['Empty and rinse the jar.', 'Remove the metal lid and recycle it separately.'],
   ARRAY['Broken glass: wrap it safely and handle with care.'], 'Demo content — illustrative, pending verification against local practices.'),
  ('w6', 'Used battery', 'hazardous', 'Household batteries such as AA, AAA and button cells.', 'special_handling',
   ARRAY['Do NOT put batteries in general waste or recycling bins.', 'Take them to a collection point that accepts hazardous waste.'],
   ARRAY['Store used batteries in a dry container.', 'Tape the terminals of button cells or lithium batteries.'],
   ARRAY['Batteries can leak or catch fire if crushed or damaged.', 'Keep away from children and heat.'], 'Demo content — illustrative, pending verification against local practices.'),
  ('w7', 'Old mobile phone', 'ewaste', 'Unused or broken smartphones and feature phones.', 'special_handling',
   ARRAY['Take it to an e-waste collection point.', 'Ask the retailer whether they accept old devices.'],
   ARRAY['Back up and erase your personal data (factory reset).', 'Remove the SIM and memory cards.', 'Remove the battery if it is removable.'],
   ARRAY['Contains batteries and materials that should not go in general waste.', 'Erase personal data before handing the device over.'], 'Demo content — illustrative, pending verification against local practices.'),
  ('w8', 'Food leftovers', 'organic', 'Vegetable peels, fruit scraps and leftover food.', 'compostable',
   ARRAY['Compost at home if you can.', 'Otherwise place in the food/organic waste bin.'],
   ARRAY['Drain excess liquid.', 'Remove packaging and plastic.'],
   ARRAY['Avoid putting meat or oily food in a home compost heap.'], 'Demo content — illustrative, pending verification against local practices.'),
  ('w9', 'Plastic shopping bag', 'plastic', 'Thin carrier bags and plastic film.', 'conditional',
   ARRAY['Reuse bags where possible.', 'Check if a nearby point accepts plastic film; otherwise use general waste.'],
   ARRAY['Shake out crumbs.', 'Keep bags dry and clean.', 'Bundle bags together.'],
   ARRAY[]::text[], 'Demo content — illustrative, pending verification against local practices.'),
  ('w10', 'Steel food can', 'metal', 'Canned food tins.', 'recyclable',
   ARRAY['Place in the metal recycling bin.'],
   ARRAY['Empty and rinse.', 'Press the lid inside the can to avoid sharp edges.'],
   ARRAY['Edges can be sharp — handle with care.'], 'Demo content — illustrative, pending verification against local practices.'),
  ('w11', 'Old T-shirt', 'textiles', 'Worn clothing and fabric.', 'conditional',
   ARRAY['Donate clothes that are still wearable.', 'Take worn fabric to a textile collection point if available.'],
   ARRAY['Wash the item.', 'Place it in a clean, dry bag.'],
   ARRAY[]::text[], 'Demo content — illustrative, pending verification against local practices.'),
  ('w12', 'Fluorescent light bulb', 'hazardous', 'Tube lights and compact fluorescent lamps (CFL).', 'special_handling',
   ARRAY['Take to a collection point that accepts hazardous waste.', 'Do not put in general waste or recycling bins.'],
   ARRAY['Keep the bulb in its original packaging if you still have it.', 'Store upright and safely.'],
   ARRAY['Contains small amounts of mercury.', 'If it breaks, ventilate the room and avoid touching the pieces with bare hands.'], 'Demo content — illustrative, pending verification against local practices.'),
  ('w13', 'Styrofoam food container', 'general', 'Foam takeaway boxes and packaging.', 'general',
   ARRAY['Place in general waste unless a local point states otherwise.', 'Choose reusable containers next time.'],
   ARRAY['Scrape off food leftovers.'],
   ARRAY[]::text[], 'Demo content — illustrative, pending verification against local practices.'),
  ('w14', 'Phone charger & cables', 'ewaste', 'Chargers, USB cables and small power adapters.', 'special_handling',
   ARRAY['Take to an e-waste collection point.'],
   ARRAY['Bundle cables together.', 'Remove any batteries.'],
   ARRAY['Do not burn or dismantle electronic items.'], 'Demo content — illustrative, pending verification against local practices.'),
  ('w15', 'Used cooking oil', 'hazardous', 'Leftover frying and cooking oil.', 'special_handling',
   ARRAY['Take to a collection point that accepts used cooking oil.', 'Never pour it down the sink or drain.'],
   ARRAY['Let the oil cool completely.', 'Pour into a sealable bottle or container.'],
   ARRAY['Hot oil can cause burns. Let it cool first.'], 'Demo content — illustrative, pending verification against local practices.')
ON CONFLICT (id) DO NOTHING;

INSERT INTO recycling_centres (id, name, address, latitude, longitude, accepted_category_ids, operating_hours, contact_number, description, is_demo) VALUES
  ('c1', 'Demo Recycling Point — Town Centre', 'Sample address, Sibu (unverified demo data)', 2.2873, 111.8305,
   ARRAY['paper', 'plastic', 'glass', 'metal'], 'Sample hours: Mon–Sat, 9:00 AM – 5:00 PM (unverified)', NULL,
   'Demonstration facility — not a real location. Accepts everyday recyclables in this demonstration.', true),
  ('c2', 'Demo Drop-off — Campus Area', 'Sample address, Sibu (unverified demo data)', 2.3011, 111.8452,
   ARRAY['paper', 'plastic', 'metal'], 'Sample hours: Mon–Fri, 8:00 AM – 6:00 PM (unverified)', NULL,
   'Demonstration facility — not a real location. A student-friendly drop-off point used for demonstration.', true),
  ('c3', 'Demo E-waste Collection Point', 'Sample address, Sibu (unverified demo data)', 2.2765, 111.8189,
   ARRAY['ewaste', 'hazardous'], 'Sample hours: Tue–Sat, 10:00 AM – 4:00 PM (unverified)', '+60 00-000 0000 (placeholder)',
   'Demonstration facility — not a real location. Takes small electronics and batteries in this demonstration.', true),
  ('c4', 'Demo Hazardous Waste Station', 'Sample address, Sibu (unverified demo data)', 2.2689, 111.8441,
   ARRAY['hazardous', 'ewaste'], 'Sample hours: Sat, 9:00 AM – 1:00 PM (unverified)', '+60 00-000 0001 (placeholder)',
   'Demonstration facility — not a real location. Handles bulbs, oils and batteries in this demonstration.', true),
  ('c5', 'Demo Community Bin Hub — Riverside', 'Sample address, Sibu (unverified demo data)', 2.2931, 111.8217,
   ARRAY['paper', 'plastic', 'glass', 'organic', 'textiles'], 'Sample hours: Daily, 7:00 AM – 7:00 PM (unverified)', NULL,
   'Demonstration facility — not a real location. Community hub with sorted bins and a textile donation box.', true),
  ('c6', 'Demo Glass & Metal Depot', 'Sample address, Sibu (unverified demo data)', 2.3102, 111.8133,
   ARRAY['glass', 'metal'], 'Sample hours: Mon–Fri, 8:30 AM – 4:30 PM (unverified)', '+60 00-000 0002 (placeholder)',
   'Demonstration facility — not a real location. Bulk glass and metal drop-off for demonstration purposes.', true),
  -- Real facility (SMC news / The Star / DayakDaily, April 2022). The pin is the middle of Jalan Mantis, not the exact building.
  ('c7', 'SMC E-waste Collection Centre — Grand Height', 'Taman Grand Heights, Jalan Mantis, Sibu', 2.2522, 111.8503,
   ARRAY['ewaste'], 'Saturdays, 8:00 AM – 12:00 noon (reported in 2022, confirm with SMC before you go)', NULL,
   'E-waste collection centre opened by Sibu Municipal Council in April 2022. The map pin is approximate.', false),
  -- Real places. Source: Tzu Chi Malaysia / Tzu Chi Sarawak recycling pages, checked 24 Dec 2026.
  ('c8', 'Tzu Chi Recycling Centre — Rejang Park', 'Lot 1605, Lorong Rejang Park 14, 96000 Sibu', 2.3086, 111.8384,
   ARRAY['paper', 'plastic', 'glass', 'metal', 'ewaste', 'textiles'], 'Mon–Sat, 9:00 – 11:00 AM (closing time varies by source, confirm first)', '084-349 712',
   E'Run by Tzu Chi volunteers.\n\nAccepted: paper and cardboard, plastic bottles, glass bottles, food tins and aluminium cans, clothes, computers, phones and home appliances, car batteries, drink cartons, CDs and DVDs.\n\nNot accepted: furniture, mattresses, pillows, dolls, toys, undergarments, styrofoam, ceramics, wood or bamboo products, tyres, shoes, light bulbs and fluorescent tubes.\n\nPlease sort and clean your recyclables before sending them.', false),
  ('c9', 'Tzu Chi Recycling Centre — Pahlawan Bus Terminal', 'Lorong Pahlawan 7, 96000 Sibu', 2.3053, 111.8499,
   ARRAY['paper', 'plastic', 'glass', 'metal', 'ewaste', 'textiles'], 'Sundays, 2:00 – 4:00 PM', '084-349 712',
   E'Run by Tzu Chi volunteers. The pin marks the bus terminal, not the exact spot.\n\nAccepted: paper and cardboard, plastic bottles, glass bottles, food tins and aluminium cans, clothes, computers, phones and home appliances, car batteries, drink cartons, CDs and DVDs.\n\nNot accepted: furniture, mattresses, pillows, dolls, toys, undergarments, styrofoam, ceramics, wood or bamboo products, tyres, shoes, light bulbs and fluorescent tubes.\n\nPlease sort and clean your recyclables before sending them.', false),
  ('c10', 'Tzu Chi Recycling Centre — Taman Seduan', 'Lorong Taman Seduan 8, 96000 Sibu', 2.3121, 111.8452,
   ARRAY['paper', 'plastic', 'glass', 'metal', 'ewaste', 'textiles'], 'Sundays, 7:00 – 8:00 AM', '084-349 712',
   E'Run by Tzu Chi volunteers.\n\nAccepted: paper and cardboard, plastic bottles, glass bottles, food tins and aluminium cans, clothes, computers, phones and home appliances, car batteries, drink cartons, CDs and DVDs.\n\nNot accepted: furniture, mattresses, pillows, dolls, toys, undergarments, styrofoam, ceramics, wood or bamboo products, tyres, shoes, light bulbs and fluorescent tubes.\n\nPlease sort and clean your recyclables before sending them.', false),
  ('c11', 'Tzu Chi Recycling Point — Farley', 'Farley, Sibu', 2.2656, 111.862,
   ARRAY['paper', 'plastic', 'glass', 'metal', 'ewaste', 'textiles'], 'Every 3rd Sunday of the month, 8:00 – 11:00 AM (one source says 4th Sunday, confirm first)', '084-349 712',
   E'Monthly collection point run by Tzu Chi volunteers.\n\nAccepted: paper and cardboard, plastic bottles, glass bottles, food tins and aluminium cans, clothes, computers, phones and home appliances, car batteries, drink cartons, CDs and DVDs.\n\nNot accepted: furniture, mattresses, pillows, dolls, toys, undergarments, styrofoam, ceramics, wood or bamboo products, tyres, shoes, light bulbs and fluorescent tubes.\n\nPlease sort and clean your recyclables before sending them.', false)
ON CONFLICT (id) DO NOTHING;

-- Databases set up before 2 Jan 2027 have the shorter Tzu Chi list. Rows an admin has changed are left alone.
UPDATE recycling_centres SET
  accepted_category_ids = ARRAY['paper', 'plastic', 'glass', 'metal', 'ewaste', 'textiles'],
  description = replace(description, ' Accepted items are typical for Tzu Chi, not confirmed for this point. Call before you go.', E'\n\nAccepted: paper and cardboard, plastic bottles, glass bottles, food tins and aluminium cans, clothes, computers, phones and home appliances, car batteries, drink cartons, CDs and DVDs.\n\nNot accepted: furniture, mattresses, pillows, dolls, toys, undergarments, styrofoam, ceramics, wood or bamboo products, tyres, shoes, light bulbs and fluorescent tubes.\n\nPlease sort and clean your recyclables before sending them.'),
  updated_at = now()
WHERE id IN ('c8', 'c9', 'c10', 'c11') AND accepted_category_ids = ARRAY['paper', 'plastic', 'metal']
  AND description LIKE '%Accepted items are typical for Tzu Chi, not confirmed for this point. Call before you go.';
UPDATE campaigns SET
  accepted_category_ids = ARRAY['paper', 'plastic', 'glass', 'metal', 'ewaste', 'textiles'],
  description = replace(description, 'Dates and accepted items are not confirmed for Sibu, so call before you go.', E'The date is not confirmed, so check first.\n\nAccepted: paper and cardboard, plastic bottles, glass bottles, food tins and aluminium cans, clothes, computers, phones and home appliances, car batteries, drink cartons, CDs and DVDs.\n\nNot accepted: furniture, mattresses, pillows, dolls, toys, undergarments, styrofoam, ceramics, wood or bamboo products, tyres, shoes, light bulbs and fluorescent tubes.\n\nPlease sort and clean your recyclables before sending them.')
WHERE id LIKE 'tzuchi-farley-%' AND accepted_category_ids = ARRAY['paper', 'plastic', 'metal']
  AND description LIKE '%Dates and accepted items are not confirmed for Sibu, so call before you go.';

INSERT INTO tips (title, body) VALUES
  ('Eco tip', 'Rinse bottles and jars quickly before recycling. A clean item is far more likely to be accepted.'),
  ('Eco tip', 'Flatten cardboard boxes to save space and make collection easier.'),
  ('Eco tip', 'Keep batteries and bulbs out of general waste. Take them to a hazardous-waste collection point.'),
  ('Eco tip', 'Not sure about an item? Search the waste guide or scan it before you throw it away.'),
  ('Eco tip', 'Bring a reusable bag when you shop to cut down on plastic bags.')
ON CONFLICT (body) DO NOTHING;

-- Real event: Tzu Chi's Sarawak page lists Farley as "every 3rd Sunday of the month,
-- 8.00am-11.00am" (checked 30 Dec 2026). Add the 2028 dates when they are due.
INSERT INTO campaigns (id, title, description, organiser, location_name, latitude, longitude, starts_at, ends_at, accepted_category_ids, contact_number)
SELECT 'tzuchi-farley-' || to_char(day, 'YYYY-MM'), 'Tzu Chi Monthly Recycling Collection — Farley',
       E'Tzu Chi volunteers collect recyclables here every 3rd Sunday of the month. The date is not confirmed, so check first.\n\nAccepted: paper and cardboard, plastic bottles, glass bottles, food tins and aluminium cans, clothes, computers, phones and home appliances, car batteries, drink cartons, CDs and DVDs.\n\nNot accepted: furniture, mattresses, pillows, dolls, toys, undergarments, styrofoam, ceramics, wood or bamboo products, tyres, shoes, light bulbs and fluorescent tubes.\n\nPlease sort and clean your recyclables before sending them.',
       'Tzu Chi Sibu', 'Farley, Sibu', 2.2656, 111.8620,
       (day + time '08:00') AT TIME ZONE 'Asia/Kuching', (day + time '11:00') AT TIME ZONE 'Asia/Kuching',
       ARRAY['paper', 'plastic', 'glass', 'metal', 'ewaste', 'textiles'], '084-349 712'
FROM unnest(ARRAY['2027-01-17', '2027-02-21', '2027-03-21', '2027-04-18', '2027-05-16', '2027-06-20', '2027-07-18', '2027-08-15', '2027-09-19', '2027-10-17', '2027-11-21', '2027-12-19']::date[]) AS day
WHERE day >= current_date
ON CONFLICT (id) DO NOTHING;

-- Sample collection schedule, only added when the table is empty.
INSERT INTO collection_schedules (title, scheduled_at, category, location, source)
SELECT * FROM (VALUES
  ('Recyclables collection',       date_trunc('day', now()) + interval '1 day 8 hours',  'Recyclables',   'Your street (sample)',           'demo'),
  ('General waste collection',     date_trunc('day', now()) + interval '3 days 7 hours', 'General waste', 'Your street (sample)',           'demo'),
  ('Bulky & e-waste drop-off day', date_trunc('day', now()) + interval '9 days 10 hours','E-waste',       'Demo E-waste Collection Point',  'demo')
) AS v(title, scheduled_at, category, location, source)
WHERE NOT EXISTS (SELECT 1 FROM collection_schedules);
