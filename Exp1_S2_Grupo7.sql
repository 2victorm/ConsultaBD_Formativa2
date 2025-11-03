-- CASO 1

SELECT 
    f.numfactura                AS "N° Factura",
    TO_CHAR(f.fecha, 'DD "de" Month YYYY', 'NLS_DATE_LANGUAGE=SPANISH') AS "Fecha Emisión",
    LPAD(f.rutcliente, 10, '0') AS "RUT Cliente",
    TO_CHAR(ROUND(f.neto),  '$999G999G999') AS "Monto Neto",
    TO_CHAR(ROUND(f.iva),   '$999G999G999') AS "Monto Iva",
    TO_CHAR(ROUND(f.total), '$999G999G999') AS "Total Factura",
    CASE 
        WHEN f.total <= 50000 THEN 'Bajo'
        WHEN f.total BETWEEN 50001 AND 100000 THEN 'Medio'
        ELSE 'Alto'
    END AS "Categoría Monto",
    CASE 
        WHEN f.codpago = 1 THEN 'EFECTIVO'
        WHEN f.codpago = 2 THEN 'TARJETA DEBITO'
        WHEN f.codpago = 3 THEN 'TARJETA CREDITO'
        ELSE 'CHEQUE'
    END AS "Forma de Pago"
FROM 
    factura f
WHERE 
    EXTRACT(YEAR FROM f.fecha) = EXTRACT(YEAR FROM SYSDATE) - 1
ORDER BY 
    f.fecha DESC,
    f.neto DESC;


-- CASO 2

SELECT
    LPAD(c.rutcliente, 12, '*')                               AS "RUT",
    INITCAP(c.nombre)                                         AS "Cliente",
    NVL(TO_CHAR(c.telefono), 'Sin teléfono')                  AS "TELÉFONO",
    NVL(TO_CHAR(c.codcomuna), 'Sin comuna')                   AS "N° COMUNA",
    c.estado                                                  AS "ESTADO",
    CASE
        WHEN c.credito IS NOT NULL
             AND c.credito > 0
             AND (c.saldo / c.credito) < 0.5 THEN
            'Bueno ('  || TO_CHAR(c.credito - c.saldo, '$999G999G999') || ')'
        WHEN c.credito IS NOT NULL
             AND c.credito > 0
             AND (c.saldo / c.credito) BETWEEN 0.5 AND 0.8 THEN
            'Regular ('|| TO_CHAR(c.saldo, '$999G999G999') || ')'
        ELSE
            'Crítico'
    END                                                       AS "Estado Crédito",
    NVL(
        UPPER(SUBSTR(c.mail, INSTR(c.mail, '@') + 1)),
        'Correo no registrado'
    )                                                         AS "Dominio Correo"
FROM
    cliente c
WHERE
    c.estado = 'A'
    AND c.credito > 0
ORDER BY
    c.nombre ASC;
    
    
-- CASO 3

SELECT
    p.codproducto                                                    AS "ID",
    INITCAP(p.descripcion)                                           AS "Descripción de Producto",
    NVL(TO_CHAR(p.valorcompradolar, '999G999D99'), 'Sin registro')   AS "Compra en USD",
    CASE
        WHEN p.valorcompradolar IS NULL THEN
            'Sin registro'
        ELSE
            TO_CHAR(ROUND(p.valorcompradolar * &TIPOCAMBIO_DOLAR),
                    '$999G999G999') || ' PESOS'
    END                                                              AS "USD convertido",
    NVL(TO_CHAR(p.totalstock), 'Sin datos')                          AS "Stock",
    CASE
        WHEN p.totalstock IS NULL THEN
            'Sin datos'
        WHEN p.totalstock < &UMBRAL_BAJO THEN
            '¡ALERTA stock muy bajo!'
        WHEN p.totalstock BETWEEN &UMBRAL_BAJO AND &UMBRAL_ALTO THEN
            '¡Reabastecer pronto!'
        ELSE
            'OK'
    END                                                              AS "Alerta Stock",
    CASE
        WHEN p.totalstock > 80 THEN
            TO_CHAR(ROUND(p.vunitario * 0.9), '$99G999G999')
        ELSE
            'N/A'
    END                                                              AS "Precio Oferta"
FROM
    producto p
WHERE
    UPPER(p.descripcion) LIKE '%ZAPATO%'
    AND p.procedencia = 'I'
ORDER BY
    p.codproducto DESC;
