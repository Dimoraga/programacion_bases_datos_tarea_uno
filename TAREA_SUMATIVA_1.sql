/* Primera evaluación sumativa correspondiente al curso Programación de 
Bases de Datos */

-- Caso Planteado : Empresa TRUCK RENTAL 

/* Conforme a las instrucciones recibidas es necesario implementar un
bloque PL/SQL que permita generar los nombres de usuario y las claves de acceso
para los empleados de la empresa TRUCK RENTAL, considerando las instrucciones 
otorgadas. De esta manera se tendrá trazabilidad y control del acceso al sistema
*/


-- Se activa la salida por pantalla para ver los mensajes
SET SERVEROUTPUT ON;

-- Se proceden a declarar las variables escalares
DECLARE 

    -- Parámetros escalares
    v_id_emp_inicio NUMBER := 100; -- Se parametriza el ID_EMP inicial
    v_id_emp_limite NUMBER := 320; -- Se parametriza el ID_EMP final
    v_fecha_proceso DATE := SYSDATE; -- Fecha de proceso. Ajustar si es necesario, ej: TO_DATE('01/01/2023', 'DD/MM/YYYY')

    -- Variable de control del loop
    v_id_emp NUMBER;


    -- variables para datos de empleados

	v_nom_com_emp  VARCHAR2(150); -- nombre completo empleado 
	v_nom_usu  VARCHAR2(150); -- nombre de usuario
	v_cla_usu  VARCHAR2(150); -- clave de usuario
	v_run_emp EMPLEADO.NUMRUN_EMP%TYPE; -- RUN empleado
	v_dv_run_emp EMPLEADO.DVRUN_EMP%TYPE; -- Dígito verificador del RUN del empleado 
	v_pri_est  CHAR(1); -- Primera letra de estado civil en minúscula
	v_treletra_nom VARCHAR2(3); -- Tres primeras letras del primer nombre del empleado
	v_cant_letra_nom NUMBER; -- Cantidad de letras del primer nombre del empleado
	v_ult_dig_sueldo NUMBER; -- último dígito del sueldo base del empleado
	v_q_anios_emp NUMBER; -- cantidad de años que lleva el empleado en la empresa
    v_ter_dig_run CHAR(1); -- tercer dígito del RUN del empleado
    v_ano_nac_emp NUMBER; -- año de nacimiento del empleado
    v_tres_ult_dig_sueldo NUMBER; -- tres últimos dígitos del sueldo base del empleado
    v_ape_pat_emp VARCHAR2(50); -- apellido paterno del empleado
    v_id_estado_civil EMPLEADO.ID_ESTADO_CIVIL%TYPE; -- id estado civil del empleado
    v_mes_actual NUMBER; -- mes actual de la base de datos
    v_ano_actual NUMBER; -- año actual de la base de datos





BEGIN
-- Se inicializa el contador del loop
v_id_emp := v_id_emp_inicio;
-- Se seleccionan los datos de los empleados

LOOP
	BEGIN 
		SELECT
			emp.ID_EMP,
			emp.NUMRUN_EMP,
			emp.DVRUN_EMP,
			emp.PNOMBRE_EMP ||' '|| emp.SNOMBRE_EMP||' '|| emp.APPATERNO_EMP||' '||emp.APMATERNO_EMP,
			LOWER(SUBSTR(est.NOMBRE_ESTADO_CIVIL, 1,1)), -- Se extrae la primera letra de estado_civil en minúscula
			SUBSTR(emp.PNOMBRE_EMP,1,3), -- Se extrae las primeras tres letras del primer nombre del empleado
			LENGTH(emp.PNOMBRE_EMP), -- Cuenta la cantidad de letras del primer nombre del empleado
			SUBSTR(TO_CHAR(emp.SUELDO_BASE), -1), -- Se extrae el último dígito del sueldo del empleado
			TRUNC(MONTHS_BETWEEN(v_fecha_proceso, emp.FECHA_CONTRATO)/12), -- Cantidad de años que el trabajador lleva en la empresa
            SUBSTR(TO_CHAR(emp.NUMRUN_EMP), 3, 1), -- Se extrae el tercer dígito del RUN del empleado
            EXTRACT(YEAR FROM emp.FECHA_NAC), -- Se extrae el año de nacimiento del empleado
            TO_NUMBER(SUBSTR(TO_CHAR(emp.SUELDO_BASE), -3)), -- Se extraen los tres últimos dígitos del sueldo base
            emp.APPATERNO_EMP, -- apellido paterno del empleado
            emp.ID_ESTADO_CIVIL, -- id estado civil del empleado
            EXTRACT(MONTH FROM v_fecha_proceso), -- mes actual de la base de datos
            EXTRACT(YEAR FROM v_fecha_proceso) -- año actual de la base de datos
		INTO	
			v_id_emp,
			v_run_emp,
			v_dv_run_emp,
			v_nom_com_emp,
			v_pri_est,
			v_treletra_nom,
			v_cant_letra_nom,
			v_ult_dig_sueldo,
			v_q_anios_emp,
            v_ter_dig_run,
            v_ano_nac_emp,
            v_tres_ult_dig_sueldo,
            v_ape_pat_emp,
            v_id_estado_civil,
            v_mes_actual,
            v_ano_actual



		FROM
			EMPLEADO emp
			JOIN ESTADO_CIVIL est ON (emp.ID_ESTADO_CIVIL = est.ID_ESTADO_CIVIL)
		WHERE emp.ID_EMP = v_id_emp;
		
		/* Generación del nombre de usuario: 
        
        primera letra estado civil  en minúscula 
        + Las tres primeras letras del primer nombre del empleado + 
        + El largo del primero nombre del empleado 
        + Un asterisco
        + El último dígito de su sueldo base
        + El dígito verificador del RUN del empleado
        + La cantidad de años que lleva en la empresa el empleado
        + Si el empleado lleva menos de 10 años en la empresa se agrega una X
        
        */
		v_nom_usu := v_pri_est || v_treletra_nom || v_cant_letra_nom || '*' || v_ult_dig_sueldo || v_dv_run_emp || v_q_anios_emp;
		IF v_q_anios_emp < 10 THEN
			v_nom_usu := v_nom_usu || 'X';
		END IF;
		
		/* Generación de la clave del usuario la cual será la unión de:
        a) El tercer dígito del RUN del empleado,
        b) El año de nacimiento del empleado aumentado en dos,
        c) Los tres últimos dígitos del sueldo base disminuido en uno,
        d) Dos letras de su apellido paterno, en minúscula, de acuerdo a lo siguiente:
            - Si es casado o con acuerdo de unión civil, las dos primeras letras.
            - Si es divorciado o soltero, la primera y última letra.
            - Si es viudo, la antepenúltima y penúltima letra.
            - Si es separado las dos últimas letras.
        e) La identificación del empleado,
        f) El mes y el año de la base de datos (en formato númerico).

        */

		v_cla_usu :=  v_ter_dig_run || (v_ano_nac_emp + 2) || (v_tres_ult_dig_sueldo - 1) || 
                        CASE 
                            WHEN v_id_estado_civil IN (1, 2) THEN LOWER(SUBSTR(v_ape_pat_emp, 1, 2)) -- en caso que sea casado o tenga una unión civil
                            WHEN v_id_estado_civil IN (3, 4) THEN LOWER(SUBSTR(v_ape_pat_emp, 1, 1) || SUBSTR(v_ape_pat_emp, -1, 1)) -- si el empleado es divorciado o soltero
                            WHEN v_id_estado_civil = 5 THEN LOWER(SUBSTR(v_ape_pat_emp, LENGTH(v_ape_pat_emp)-2, 2)) -- si el empleado es viudo
                            WHEN v_id_estado_civil = 6 THEN LOWER(SUBSTR(v_ape_pat_emp, -2, 2)) -- si el empleado es separado
                            
                        END ||
                        v_id_emp ||
                        TO_CHAR(v_mes_actual, 'FM00') || v_ano_actual;
           

		-- Se insertan los datos en la tabla USUARIO_CLAVE
		INSERT INTO USUARIO_CLAVE (ID_EMP, NUMRUN_EMP, DVRUN_EMP, NOMBRE_EMPLEADO, NOMBRE_USUARIO, CLAVE_USUARIO)	
		VALUES (v_id_emp, v_run_emp, v_dv_run_emp, v_nom_com_emp, v_nom_usu, v_cla_usu);
		
		DBMS_OUTPUT.PUT_LINE('Usuario: ' || v_nom_usu || ' | Clave: ' || v_cla_usu || ' | Empleado: ' || v_nom_com_emp || ' creado exitosamente');
		
	EXCEPTION
		WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('No se encontró empleado con ID_EMP: ' || v_id_emp);
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Error al procesar empleado con ID_EMP: ' || v_id_emp || '. Error: ' || SQLERRM);
        END;

-- Control de la iteración del LOOP
    v_id_emp := v_id_emp + 10;
    EXIT WHEN v_id_emp > v_id_emp_limite;  -- El ciclo iterativo LOOP finaliza cuando se supere al último empleado
    END LOOP; -- Se finaliza el LOOP

-- COMMIT; -- Si todo está bien ejecutado, con el COMMIT se confirman los cambios en la base de datos.

DBMS_OUTPUT.PUT_LINE('Proceso completado. Rango de empleados: ' || v_id_emp_inicio || ' al ' || v_id_emp_limite || '.');

END; -- Final de todo el bloque PL/SQL
/