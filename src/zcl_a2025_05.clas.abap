CLASS zcl_a2025_05 DEFINITION INHERITING FROM zcl_a2025_base PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES:
      tt_range  TYPE RANGE OF ty_big_int.

    DATA:
      mt_table TYPE tt_big_int,
      mt_range TYPE tt_range.
    METHODS:
      init_tables REDEFINITION,
      get_result1 REDEFINITION,
      get_result2 REDEFINITION.
ENDCLASS.



CLASS zcl_a2025_05 IMPLEMENTATION.
  METHOD init_tables.
    DATA(lv_range_mode) = abap_true.
    LOOP AT it_input INTO DATA(lv_input).
      IF lv_input IS INITIAL.
        lv_range_mode = abap_false.
        CONTINUE.
      ENDIF.

      IF lv_range_mode = abap_true.
        SPLIT lv_input AT '-' INTO DATA(lv_from)
                                   DATA(lv_to).
        APPEND VALUE #( sign   = 'I'
                        option = 'BT'
                        low    = lv_from
                        high   = lv_to ) TO mt_range[].
      ELSE.
        APPEND lv_input TO mt_table.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_result1.
    LOOP AT mt_table INTO DATA(lv_food).
      CHECK lv_food IN mt_range[].
      rv_sum += 1.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_result2.
    DATA(lt_order) = VALUE tt_big_int( ).
    DO 4 TIMES.
      APPEND 0 TO lt_order[].
    ENDDO.

    DO.
      DATA(lv_ok) = abap_true.
      SORT mt_range BY low high.

      LOOP AT mt_range ASSIGNING FIELD-SYMBOL(<lfs_range>).
        LOOP AT mt_range ASSIGNING FIELD-SYMBOL(<lfs_range2>) FROM sy-tabix + 1.
          CHECK <lfs_range>-high  >= <lfs_range2>-low
            AND <lfs_range>-low   <= <lfs_range2>-high.

          lt_order[ 1 ] = <lfs_range>-low.
          lt_order[ 2 ] = <lfs_range>-high.
          lt_order[ 3 ] = <lfs_range2>-low.
          lt_order[ 4 ] = <lfs_range2>-high.
          SORT lt_order BY table_line.

          <lfs_range>-low   = lt_order[ 1 ].
          <lfs_range>-high  = lt_order[ 2 ].
          <lfs_range2>-low  = lt_order[ 2 ] + 1.
          <lfs_range2>-high = lt_order[ 4 ].

          lv_ok = abap_false.
          EXIT.
        ENDLOOP.
      ENDLOOP.

      IF lv_ok = abap_true.
        EXIT.
      ENDIF.
    ENDDO.

    LOOP AT mt_range[] ASSIGNING <lfs_range>.
      rv_sum += ( <lfs_range>-high - <lfs_range>-low + 1 ).
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
