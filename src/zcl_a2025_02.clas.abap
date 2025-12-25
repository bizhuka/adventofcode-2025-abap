CLASS zcl_a2025_02 DEFINITION INHERITING FROM zcl_a2025_base PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    DATA:
      mt_input  TYPE string_table.

    METHODS:
      init_tables REDEFINITION,
      get_result1 REDEFINITION,
      get_result2 REDEFINITION,

      get_doubles
        IMPORTING
                  iv_from          TYPE ty_big_int
                  iv_to            TYPE ty_big_int
        RETURNING VALUE(rt_double) TYPE tt_big_int,

      get_repeats
        IMPORTING
                  iv_from          TYPE ty_big_int
                  iv_to            TYPE ty_big_int
        RETURNING VALUE(rt_double) TYPE tt_big_int.
ENDCLASS.



CLASS zcl_a2025_02 IMPLEMENTATION.
  METHOD init_tables.
    SPLIT it_input[ 1 ] AT `,` INTO TABLE mt_input[].
  ENDMETHOD.

  METHOD get_result1.
    LOOP AT mt_input ASSIGNING FIELD-SYMBOL(<lfs_pair>).
      SPLIT <lfs_pair> AT '-' INTO DATA(lv_from)
                                   DATA(lv_to).

      LOOP AT get_doubles( iv_from = CONV #( lv_from )
                           iv_to   = CONV #( lv_to ) ) INTO DATA(lv_number).
        rv_sum += lv_number.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_result2.
    LOOP AT mt_input ASSIGNING FIELD-SYMBOL(<lfs_pair>).
      SPLIT <lfs_pair> AT '-' INTO DATA(lv_from)
                                   DATA(lv_to).

      LOOP AT get_repeats( iv_from = CONV #( lv_from )
                           iv_to   = CONV #( lv_to ) ) INTO DATA(lv_number).
        rv_sum += lv_number.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_doubles.

    DATA(lv_current) = iv_from - 1.
    WHILE lv_current < iv_to.
      lv_current += 1.

      DATA(lv_number) = |{ lv_current }|.
      DATA(lv_char_count) = strlen( lv_number ).
      CHECK lv_char_count MOD 2 = 0.

      DATA(lv_half) = lv_char_count DIV 2.

      DATA(lv_part1) = substring( val = lv_number len = lv_half ).
      DATA(lv_part2) = substring( val = lv_number off = lv_half ).

      CHECK lv_part1 = lv_part2.
      APPEND lv_current TO rt_double[].
    ENDWHILE.
  ENDMETHOD.

  METHOD get_repeats.
    DATA(lv_current) = iv_from - 1.
    WHILE lv_current < iv_to.
      lv_current += 1.

      DATA(lv_number) = |{ lv_current }|.
      DATA(lv_char_count) = strlen( lv_number ).

      DATA(lv_half) = lv_char_count DIV 2.

      DO lv_half TIMES.
        DATA(lv_index) = sy-index.
        DATA(lv_part1) = substring( val = lv_number len = lv_index ).

        DATA(lv_clone) = repeat( val = lv_part1
                                 occ = lv_char_count / lv_index ).

        CHECK lv_clone = lv_number.
        APPEND lv_current TO rt_double[].
        EXIT.
      ENDDO.
    ENDWHILE.
  ENDMETHOD.

ENDCLASS.
