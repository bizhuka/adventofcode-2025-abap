CLASS zcl_a2025_11 DEFINITION INHERITING FROM zcl_a2025_base PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.

    TYPES:
      BEGIN OF ts_connection,
        from TYPE string,
        to   TYPE string,
      END OF ts_connection,
      tt_connection TYPE SORTED TABLE OF ts_connection WITH UNIQUE KEY from to,

      BEGIN OF ts_cache,
        node  TYPE string,
        count TYPE ty_big_int,
      END OF ts_cache,
      tt_cache TYPE HASHED TABLE OF ts_cache WITH UNIQUE KEY node.

    DATA:
      mt_connection TYPE tt_connection,
      mt_cache      TYPE tt_cache.

    METHODS:
      init_tables REDEFINITION,
      get_result1 REDEFINITION,
      get_result2 REDEFINITION,

      _count_paths
        IMPORTING
          iv_from         TYPE string
          iv_to           TYPE string
        RETURNING
          VALUE(rv_count) TYPE ty_big_int.
ENDCLASS.



CLASS zcl_a2025_11 IMPLEMENTATION.
  METHOD init_tables.
    LOOP AT it_input INTO DATA(lv_input).
      SPLIT lv_input AT `: ` INTO DATA(lv_from)
                                  DATA(lv_to_string).
      SPLIT lv_to_string AT ` ` INTO TABLE DATA(lt_to).
      LOOP AT lt_to INTO DATA(lv_to).
        INSERT VALUE #( from = lv_from
                        to   = lv_to ) INTO TABLE mt_connection.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_result1.
    CLEAR mt_cache.
    rv_sum = _count_paths( iv_from = 'you' iv_to = 'out' ).
  ENDMETHOD.

  METHOD get_result2.
    " Path 1: svr -> dac -> fft -> out
    CLEAR mt_cache.
    DATA(lv_svr_dac) = _count_paths( iv_from = 'svr' iv_to = 'dac' ).
    CLEAR mt_cache.
    DATA(lv_dac_fft) = _count_paths( iv_from = 'dac' iv_to = 'fft' ).
    CLEAR mt_cache.
    DATA(lv_fft_out) = _count_paths( iv_from = 'fft' iv_to = 'out' ).

    DATA(lv_path1) = lv_svr_dac * lv_dac_fft * lv_fft_out.

    " Path 2: svr -> fft -> dac -> out
    CLEAR mt_cache.
    DATA(lv_svr_fft) = _count_paths( iv_from = 'svr' iv_to = 'fft' ).
    CLEAR mt_cache.
    DATA(lv_fft_dac) = _count_paths( iv_from = 'fft' iv_to = 'dac' ).
    CLEAR mt_cache.
    DATA(lv_dac_out) = _count_paths( iv_from = 'dac' iv_to = 'out' ).

    DATA(lv_path2) = lv_svr_fft * lv_fft_dac * lv_dac_out.

    rv_sum = lv_path1 + lv_path2.
  ENDMETHOD.

  METHOD _count_paths.
    IF iv_from = iv_to.
      rv_count = 1.
      RETURN.
    ENDIF.

    ASSIGN mt_cache[ node = iv_from ] TO FIELD-SYMBOL(<ls_cache>).
    IF sy-subrc = 0.
      rv_count = <ls_cache>-count.
      RETURN.
    ENDIF.

    DATA(lv_sum) = VALUE ty_big_int( ).

    LOOP AT mt_connection ASSIGNING FIELD-SYMBOL(<ls_conn>) WHERE from = iv_from.
      lv_sum += _count_paths( iv_from = <ls_conn>-to iv_to = iv_to ).
    ENDLOOP.

    INSERT VALUE #( node = iv_from count = lv_sum ) INTO TABLE mt_cache.
    rv_count = lv_sum.
  ENDMETHOD.

ENDCLASS.
