INSERT INTO data_marts.messages_mart
WITH customer_application_uuid_pool AS (
    SELECT
        toUInt32(greatest(1, least(10, floor(randExponential(0.5)) + 1))) AS customer_id,
        generateUUIDv4() AS application_uuid
    FROM numbers(25)
),
uuids_arr AS (
    SELECT
        customer_id,
        groupArray(application_uuid) AS uuids_pool
    FROM customer_application_uuid_pool
    GROUP BY customer_id
),
main AS (
    SELECT
        number,
        toUInt32(greatest(1, least(10, floor(randExponential(0.4)) + 1))) AS customer_id
    FROM numbers(1000000)
)
SELECT
    main.customer_id AS customer_id,
    if(
        empty(uuids_arr.uuids_pool),
        generateUUIDv4(),
        arrayElement(
            uuids_arr.uuids_pool,
            toUInt32(rand() % length(uuids_arr.uuids_pool)) + 1
        )
    ) AS application_uuid,
    generateUUIDv4() AS message_id,
    toDateTime('2025-01-01 00:00:01', 6) + INTERVAL (rand() % 31536000) SECOND AS sent_date,
    arrayElement([
        'Google', 'Steam', 'Amazon', 'PayPal', 'Uber', 'WhatsApp', 'Meta', 'Grab', 'Airbnb',
        'Netflix', 'LinkedIn', 'Outlook', 'Twilio', 'DHL', 'Vodafone', 'monitoring', 'Spotify', 'Bolt', 'not_defined'
    ], toUInt32(greatest(1, least(19, floor(randExponential(0.3)) + 1)))) AS sender,
    toUInt64(100000000000 + (pow(randUniform(0, 1), 3) * (999999999999999 - 100000000000))) AS receiver,
    arrayElement([
        'Russian Federation', 'Kazakhstan', 'Azerbaijan', 'Kyrgyzstan', 'Tajikistan', 'Belarus',
        'Uzbekistan', 'Armenia', 'Georgia', 'Israel', 'Moldova', 'Abkhazia', 'not_defined'
    ], toUInt32(greatest(1, least(13, floor(randExponential(0.3)) + 1)))) AS country,
    toUInt32(greatest(1, least(14, floor(randExponential(0.8)) + 1))) AS segment_count,
    multiIf(
        randUniform(0, 100) < 85.0, 'DELIVRD',
        randUniform(0, 100) < 90.0, 'UNDELIV',
        randUniform(0, 100) < 93.0, 'SENT',
        randUniform(0, 100) < 95.0, 'EXPIRED',
        randUniform(0, 100) < 97.0, 'NO ROUTES',
        arrayElement(['ROUTE FAILED', 'REJECTD', 'VND CHN NOT BND', 'SUBMIT_RESP TIMEOUT', 'UNKNOWN'], toUInt32(rand() % 5 + 1))
    ) AS delivery_status,
    toUInt8(greatest(1, least(3, floor(randExponential(1.2)) + 1))) AS attempt_number,
    toUInt16(greatest(100, least(3000, randLogNormal(5.8, 0.6)))) AS delivery_time,
    toFloat32(randUniform(0.0, 1.0)) AS price,
    'USD' AS currency,
    arrayElement([
        'MTS', 'Beeline', 'MegaFon', 'Azercell', 'MKS', 'Tele2', 'All networks', 'MEGACOM(Alfa Telecom)',
        'Indigo Tajikistan', 'Beeline (Sky Mobile)', 'K-Cell', 'O!(Nurtelecom)', 'Scartel', 'MobiUZ (MTS)',
        'velcom', 'Altel', 'not_defined'
    ], toUInt32(greatest(1, least(17, floor(randExponential(0.3)) + 1)))) AS receiver_operator,
    toUInt8(if(randUniform(0, 1) < 0.8, 1, 0)) AS direction
FROM main
ANY LEFT JOIN uuids_arr ON main.customer_id = uuids_arr.customer_id;