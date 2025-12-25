CLASS zcl_a2025_01 DEFINITION INHERITING FROM zcl_a2025_base PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.

    DATA:
      mt_input       TYPE string_table,
      mv_start_index TYPE i VALUE 50.
    .
    METHODS:
      init_tables REDEFINITION,
      get_result1 REDEFINITION,
      get_result2 REDEFINITION,

      rotate IMPORTING iv_newer_security  TYPE abap_bool OPTIONAL
             RETURNING VALUE(rv_password) TYPE ty_big_int.
ENDCLASS.



CLASS zcl_a2025_01 IMPLEMENTATION.
  METHOD init_tables.
    mt_input[] = it_input[].
  ENDMETHOD.

  METHOD get_result1.
    rv_sum = rotate( ).
  ENDMETHOD.

  METHOD get_result2.
    rv_sum = rotate( abap_true ).
  ENDMETHOD.

  METHOD rotate.
    DATA(lv_current_index) = mv_start_index.

    LOOP AT mt_input ASSIGNING FIELD-SYMBOL(<lfs_row>).
      DATA(lv_sign) = SWITCH #( <lfs_row>+0(1) WHEN 'R' THEN +1
                                               WHEN 'L' THEN -1 ).
      DATA(lv_number) = CONV i( <lfs_row>+1 ).
      DATA(lv_prev_index) = lv_current_index.
      lv_current_index += ( lv_sign * lv_number ).

      " 1st part
      IF iv_newer_security <> abap_true.
        lv_current_index = lv_current_index MOD 100.
        rv_password += COND #( WHEN lv_current_index = 0 THEN 1 ).
        CONTINUE.
      ENDIF.

      " 2nd part
*      " Calculate which '100-block' (sector) we were in, and are in now.
*      DATA(lv_prev_sector) =  lv_prev_index    / 100. " DIV
*      DATA(lv_curr_sector) =  lv_current_index / 100. " DIV
*
*      " The difference is exactly the number of times we crossed or hit 0
*      rv_password += abs( lv_prev_sector - lv_curr_sector ).

      DATA(lv_start) = lv_prev_index.
      DATA(lv_end)   = lv_current_index.

      IF lv_start > lv_end.
        " Swap to make lv_start always smaller
        DATA(lv_temp) = lv_start.
        lv_start = lv_end.
        lv_end = lv_temp.
      ENDIF.
      " Find the first multiple of 100 >= lv_start
      DATA(lv_multiple) = floor( CONV decfloat34( lv_start ) / 100 ) * 100.
      IF lv_multiple < lv_start.
        lv_multiple += 100.
      ENDIF.

      " Count how many multiples of 100 are between start and end
      WHILE lv_multiple <= lv_end.
        " Don't count the start position if it's a multiple of 100
        IF lv_multiple <> lv_prev_index.
          rv_password += 1.
        ENDIF.
        lv_multiple += 100.
      ENDWHILE.

      " Reset index to ring 0-99 for the next iteration math
      lv_current_index = lv_current_index MOD 100.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
