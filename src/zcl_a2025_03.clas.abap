CLASS zcl_a2025_03 DEFINITION INHERITING FROM zcl_a2025_base PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    CONSTANTS:
      lv_order TYPE string VALUE '987654321'.

    DATA:
      mt_input  TYPE string_table,
      mv_input  TYPE string,
      mv_length TYPE i.
    METHODS:
      init_tables REDEFINITION,
      get_result1 REDEFINITION,
      get_result2 REDEFINITION,

      find_max_joltage IMPORTING iv_no_more        TYPE i
                       RETURNING VALUE(rv_joltage) TYPE ty_big_int,

      rv_find_next     IMPORTING iv_no_more        TYPE i
                                 iv_from           TYPE i
                       RETURNING VALUE(rv_joltage) TYPE ty_big_int.
ENDCLASS.



CLASS zcl_a2025_03 IMPLEMENTATION.
  METHOD init_tables.
    mt_input[] = it_input[].
  ENDMETHOD.

  METHOD get_result1.
    LOOP AT mt_input INTO mv_input.
      rv_sum += find_max_joltage( iv_no_more = 2 ).
    ENDLOOP.
  ENDMETHOD.

  METHOD get_result2.
    LOOP AT mt_input INTO mv_input.
      rv_sum += find_max_joltage( iv_no_more = 12 ).
    ENDLOOP.
  ENDMETHOD.

  METHOD find_max_joltage.
    mv_length = strlen( mv_input ).

    rv_joltage = rv_find_next( iv_no_more = iv_no_more - 1
                               iv_from    = 0 ).
  ENDMETHOD.

  METHOD rv_find_next.
    DO 9 TIMES.
      DATA(lv_index) = sy-index - 1.
      DATA(lv_char1) = lv_order+lv_index(1).

      CHECK mv_input+iv_from CS lv_char1 AND iv_from + sy-fdpos < mv_length - iv_no_more.
      DATA(lv_from) = iv_from + sy-fdpos + 1.
      IF iv_no_more = 0.
        rv_joltage = lv_char1.
        RETURN.
      ENDIF.
      rv_joltage = |{ lv_char1 }{ rv_find_next( iv_from    = lv_from
                                                iv_no_more = iv_no_more - 1 ) }|.
      RETURN.
    ENDDO.
  ENDMETHOD.

ENDCLASS.
