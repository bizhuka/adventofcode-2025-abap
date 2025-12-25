CLASS zcl_a2025_04 DEFINITION INHERITING FROM zcl_a2025_base PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES:
      tt_char1_table   TYPE STANDARD TABLE OF char1 WITH EMPTY KEY,
      tt_unique_string TYPE SORTED TABLE OF string WITH UNIQUE KEY table_line.

    DATA:
      mt_input TYPE string_table,
      x        TYPE i,
      y        TYPE i.
    METHODS:
      init_tables REDEFINITION,
      get_result1 REDEFINITION,
      get_result2 REDEFINITION,

      check_boundary
        IMPORTING iv_index1    TYPE i
                  iv_index2    TYPE i
        RETURNING VALUE(rv_ok) TYPE abap_bool,

      get_paper_count IMPORTING iv_one_time     TYPE abap_bool
                      RETURNING VALUE(rv_count) TYPE ty_big_int.
ENDCLASS.

CLASS zcl_a2025_04 IMPLEMENTATION.
  METHOD init_tables.
    mt_input[] = it_input[].
  ENDMETHOD.

  METHOD get_result1.
    rv_sum = get_paper_count( iv_one_time = abap_true ).
  ENDMETHOD.

  METHOD get_result2.
    rv_sum = get_paper_count( iv_one_time = abap_false ).
  ENDMETHOD.

  METHOD check_boundary.
    DATA(lv_x1) = iv_index1 MOD x.
    DATA(lv_y1) = iv_index1 DIV x.

    " Add row boundary check
    DATA(lv_x2) = iv_index2 MOD x.
    DATA(lv_y2) = iv_index2 DIV x.

    rv_ok = xsdbool( abs( lv_y2 - lv_y1 ) <= 1 AND abs( lv_x2 - lv_x1 ) <= 1 ).
  ENDMETHOD.

  METHOD get_paper_count.
    x = strlen( mt_input[ 1 ] ).
    y = lines( mt_input[] ).

    DATA(lt_offset) = VALUE int4_table(
     ( - x - 1 )
     ( - x )
     ( - x + 1 )
     ( - 1 )
     ( + 1 )
     ( + x - 1 )
     ( + x )
     ( + x + 1 ) ).

    DATA(lv_input_all) = concat_lines_of( mt_input ).
    DATA(lt_input)     = VALUE tt_char1_table( FOR i = 0 UNTIL i >= strlen( lv_input_all ) ( CONV #( lv_input_all+i(1) ) )  ).

    DO.
      DATA(lt_count)   = VALUE int4_table(     FOR i = 0 UNTIL i >= strlen( lv_input_all ) ( 0 ) ).
      DATA(lt_checked) = VALUE tt_unique_string( ).

      LOOP AT lt_input INTO DATA(lv_char1) WHERE table_line = '@'.
        DATA(lv_index1) = sy-tabix - 1.

        LOOP AT lt_offset INTO DATA(lv_offset).
          DATA(lv_index2) = lv_index1 + lv_offset.
          CHECK lv_index2 >= 0
            AND lv_index2 < lines( lt_input ).

          CHECK check_boundary( iv_index1 = lv_index1
                                iv_index2 = lv_index2 ) = abap_true.
          " 1 time only
          INSERT |{ nmin( val1 = lv_index1 val2 = lv_index2 ) }-{
                    nmax( val1 = lv_index1 val2 = lv_index2 ) }| INTO TABLE lt_checked[].
          CHECK sy-subrc IS INITIAL.

          DATA(lv_char2) = lt_input[ lv_index2 + 1 ].
          CHECK lv_char2 = '@'.

          lt_count[ lv_index1 + 1 ] += 1.
          lt_count[ lv_index2 + 1 ] += 1.
        ENDLOOP.
      ENDLOOP.

      DATA(lv_prev_count) = rv_count.
      LOOP AT lt_count TRANSPORTING NO FIELDS WHERE table_line < 4.
        ASSIGN lt_input[ sy-tabix ] TO FIELD-SYMBOL(<lfs_input>).
        CHECK <lfs_input> = '@'.
        rv_count += 1.
        <lfs_input> = '.'.
      ENDLOOP.

      IF iv_one_time = abap_true OR lv_prev_count = rv_count.
        EXIT.
      ENDIF.
    ENDDO.
  ENDMETHOD.
ENDCLASS.
