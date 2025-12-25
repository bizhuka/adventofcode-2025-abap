CLASS zcl_a2025_07 DEFINITION INHERITING from zcl_a2025_base PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES:
      BEGIN OF ts_splitter,
        x TYPE i,
        y TYPE i,
      END OF ts_splitter,

      BEGIN OF ts_current_pos,
        index  TYPE int4,
        weight TYPE ty_big_int,
      END OF ts_current_pos,
      tt_current_pos TYPE SORTED TABLE OF ts_current_pos WITH UNIQUE KEY index.

    DATA:
      mt_splitter    TYPE SORTED TABLE OF ts_splitter WITH UNIQUE KEY x y,
      mt_start_pos   TYPE tt_current_pos,
      mv_last_line   TYPE int4.

    METHODS:
      init_tables REDEFINITION,
      get_result1 REDEFINITION,
      get_result2 REDEFINITION.
ENDCLASS.



CLASS zcl_a2025_07 IMPLEMENTATION.
  METHOD init_tables.
    mv_last_line = lines( it_input ). " - 1.
    LOOP AT it_input INTO DATA(lv_input).
      DATA(x) = sy-tabix.
      IF x = 1.
        DATA(y) = strlen( lv_input ) DIV 2.
        ASSERT lv_input+y(1) = 'S'.
        mt_start_pos = VALUE #( ( index  = y
                                  weight = 1  ) ).
        CONTINUE.
      ENDIF.

      DO strlen( lv_input ) TIMES.
        y = sy-index - 1.
        CHECK lv_input+y(1) = '^'.
        INSERT VALUE #( x = x
                        y = y ) INTO TABLE mt_splitter[].
      ENDDO.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_result1.
    DATA(lv_start)       = 2.
    DATA(lt_current_pos) = mt_start_pos[].
    WHILE lv_start < mv_last_line.
      lv_start += 1.
      DATA(lt_new_pos) = VALUE tt_current_pos( ).
      LOOP AT lt_current_pos ASSIGNING FIELD-SYMBOL(<lfs_current_pos>).
        ASSIGN mt_splitter[ x = lv_start
                            y = <lfs_current_pos>-index ] TO FIELD-SYMBOL(<lfs_splitter>).
        IF sy-subrc IS NOT INITIAL.
          INSERT VALUE #( index = <lfs_current_pos>-index ) INTO TABLE lt_new_pos[].
        ELSE.
          rv_sum += 1.
          INSERT VALUE #( index = <lfs_current_pos>-index - 1 ) INTO TABLE lt_new_pos[].
          INSERT VALUE #( index = <lfs_current_pos>-index + 1 ) INTO TABLE lt_new_pos[].
        ENDIF.
      ENDLOOP.

      lt_current_pos[] = lt_new_pos[].
    ENDWHILE.
  ENDMETHOD.

  METHOD get_result2.
    DATA(lv_start)       = 2.
    DATA(lt_current_pos) = mt_start_pos[].
    WHILE lv_start <= mv_last_line.
      lv_start += 1.

      DATA(lt_new_pos) = VALUE tt_current_pos( ).
      LOOP AT lt_current_pos ASSIGNING FIELD-SYMBOL(<lfs_current_pos>).
        ASSIGN mt_splitter[ x = lv_start
                            y = <lfs_current_pos>-index ] TO FIELD-SYMBOL(<lfs_splitter>).

        DATA(lt_check_index) = COND int4_table( WHEN sy-subrc IS NOT INITIAL
                                                " No splitter, particle continues down
                                                THEN VALUE #( ( <lfs_current_pos>-index ) )
                                                " Splitter found, create two new paths
                                                ELSE VALUE #( ( <lfs_current_pos>-index - 1 )
                                                              ( <lfs_current_pos>-index + 1 ) ) ).
        LOOP AT lt_check_index INTO DATA(lv_check_index).
          ASSIGN lt_new_pos[ index = lv_check_index ] TO FIELD-SYMBOL(<lfs_new_pos_split>).
          IF sy-subrc IS INITIAL.
            <lfs_new_pos_split>-weight += <lfs_current_pos>-weight.
          ELSE.
            INSERT VALUE #( index  = lv_check_index
                            weight = <lfs_current_pos>-weight ) INTO TABLE lt_new_pos.
          ENDIF.
        ENDLOOP.
      ENDLOOP.

      lt_current_pos = lt_new_pos[].
    ENDWHILE.

    LOOP AT lt_current_pos INTO DATA(ls_final_pos).
      rv_sum += ls_final_pos-weight.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
