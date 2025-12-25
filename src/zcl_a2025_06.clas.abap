CLASS zcl_a2025_06 DEFINITION INHERITING from zcl_a2025_base PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
   DATA:
      mt_input TYPE string_table.

    METHODS:
      init_tables REDEFINITION,
      get_result1 REDEFINITION,
      get_result2 REDEFINITION.
ENDCLASS.



CLASS zcl_a2025_06 IMPLEMENTATION.
  METHOD init_tables.
    mt_input = it_input.
  ENDMETHOD.

  METHOD get_result1.
    DATA(lv_last_index) = lines( mt_input ).
    DATA(mt_total)      = VALUE tt_big_int( ).
    LOOP AT mt_input INTO DATA(lv_input) FROM lv_last_index TO 1 STEP -1.
      lv_input = condense( lv_input ).
      SPLIT lv_input AT ' '  INTO TABLE DATA(lt_row).

      IF sy-tabix = lv_last_index.
        DATA(lt_operator) = lt_row[].
        CONTINUE.
      ELSEIF sy-tabix = lv_last_index - 1.
        mt_total = VALUE #( FOR <lfs_line> IN lt_row ( CONV #( <lfs_line> ) ) ).
        CONTINUE.
      ENDIF.

      LOOP AT lt_row ASSIGNING FIELD-SYMBOL(<lfs_row>).
        DATA(lv_tabix) = sy-tabix.

        DATA(lv_operator) = lt_operator[ lv_tabix ].
        CASE lv_operator.
          WHEN '+'. mt_total[ lv_tabix ] += <lfs_row>.
          WHEN '*'. mt_total[ lv_tabix ] *= <lfs_row>.
          WHEN OTHERS. MESSAGE 'Unexpected operator' TYPE 'X'.
        ENDCASE.
      ENDLOOP.
    ENDLOOP.

    rv_sum = REDUCE #(
      INIT result = CONV ty_big_int( 0 )
      FOR lv_num IN mt_total
      NEXT result += lv_num ).
  ENDMETHOD.

  METHOD get_result2.
    DATA(lv_last_char) = strlen( mt_input[ 1 ] ).
    DATA(lt_number) = VALUE tt_big_int( ).
    WHILE lv_last_char > 0.
      lv_last_char -= 1.

      DATA(lv_num) = ||.

      LOOP AT mt_input INTO DATA(lv_input).
        DATA(lv_tabix) = sy-tabix.
        DATA(lv_char) = CONV char1( lv_input+lv_last_char(1) ).

        IF lv_char IS NOT INITIAL.
          IF lv_char = '+' OR lv_char = '*'.
            DATA(mv_subtotal) = SWITCH ty_big_int( lv_char WHEN '+' THEN 0
                                                           WHEN '*' THEN 1 ).
            LOOP AT lt_number INTO DATA(lv_number).
              CASE lv_char.
                WHEN '+'. mv_subtotal += lv_number.
                WHEN '*'. mv_subtotal *= lv_number.
              ENDCASE.
            ENDLOOP.
            rv_sum += mv_subtotal.
            CLEAR lt_number[].
            CONTINUE.
          ENDIF.

          lv_num = |{ lv_num }{ lv_char }|.
        ENDIF.

        CHECK lv_tabix = lines( mt_input ) - 1 AND lv_num IS NOT INITIAL.
        APPEND lv_num TO lt_number.
      ENDLOOP.
    ENDWHILE.
  ENDMETHOD.

ENDCLASS.
