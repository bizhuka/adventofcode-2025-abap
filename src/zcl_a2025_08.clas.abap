CLASS zcl_a2025_08 DEFINITION INHERITING FROM zcl_a2025_base PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES: BEGIN OF ts_point,
             x TYPE int4,
             y TYPE int4,
             z TYPE int4,
           END OF ts_point,
           tt_point TYPE SORTED TABLE OF ts_point WITH UNIQUE KEY x y z,

           BEGIN OF ts_distance,
             first_point  TYPE REF TO ts_point,
             second_point TYPE REF TO ts_point,
             distance     TYPE f,
           END OF ts_distance,
           tt_distance TYPE STANDARD TABLE OF ts_distance WITH EMPTY KEY
                                                          WITH NON-UNIQUE SORTED KEY by_dist COMPONENTS distance,
           " Map each point to a circuit ID
           BEGIN OF ts_circuit_map,
             point      TYPE REF TO ts_point,
             circuit_id TYPE string,
           END OF ts_circuit_map.
    DATA:
      mt_points   TYPE tt_point,
      mt_distance TYPE tt_distance,
      mt_map      TYPE HASHED TABLE OF ts_circuit_map WITH UNIQUE KEY point,

      mv_result1  TYPE ty_big_int,
      mv_result2  TYPE ty_big_int.

    METHODS:
      init_tables REDEFINITION,
      get_result1 REDEFINITION,
      get_result2 REDEFINITION,
      solve,
      calc_result1 RETURNING VALUE(rv_result) TYPE ty_big_int.
ENDCLASS.



CLASS zcl_a2025_08 IMPLEMENTATION.
  METHOD init_tables.
    LOOP AT it_input INTO DATA(lv_line).
      SPLIT lv_line AT ',' INTO DATA(x)
                                DATA(y)
                                DATA(z).
      INSERT VALUE ts_point( x = x
                             y = y
                             z = z ) INTO TABLE mt_points[].
    ENDLOOP.

    LOOP AT mt_points REFERENCE INTO DATA(lr_first).
      LOOP AT mt_points REFERENCE INTO DATA(lr_second) FROM sy-tabix + 1.
        DATA(distance) = sqrt(
            ( lr_first->x - lr_second->x ) ** 2 +
            ( lr_first->y - lr_second->y ) ** 2 +
            ( lr_first->z - lr_second->z ) ** 2  ).
        INSERT VALUE #( first_point  = lr_first
                        second_point = lr_second
                        distance     = distance ) INTO TABLE mt_distance[].
      ENDLOOP.
    ENDLOOP.

    " Initialize: Every point starts in its own unique circuit
    LOOP AT mt_points REFERENCE INTO DATA(lr_point).
      INSERT VALUE #( point      = lr_point
                      circuit_id = |-{ sy-tabix }-| ) INTO TABLE mt_map[].
    ENDLOOP.

    solve( ).
  ENDMETHOD.

  METHOD get_result1.
    rv_sum = mv_result1.
  ENDMETHOD.

  METHOD get_result2.
    rv_sum = mv_result2.
  ENDMETHOD.

  METHOD solve.
    DATA(lv_sets_count) = lines( mt_points ).
    DATA(lv_limit) = COND int4( WHEN lv_sets_count < 100
                                THEN lv_sets_count DIV 2
                                ELSE 1000 ).

    " Process edges (closest first)
    LOOP AT mt_distance INTO DATA(ls_dist) USING KEY by_dist.
      DATA(lv_edges_processed) = sy-tabix.

      ASSIGN mt_map[ point = ls_dist-first_point ]  TO FIELD-SYMBOL(<ls_map_a>).
      ASSIGN mt_map[ point = ls_dist-second_point ] TO FIELD-SYMBOL(<ls_map_b>).

      " If points are in different circuits, merge them
      IF <ls_map_a>-circuit_id <> <ls_map_b>-circuit_id.
        DATA(lv_target_id) = <ls_map_a>-circuit_id.
        DATA(lv_source_id) = <ls_map_b>-circuit_id.

        " Update all points in the source circuit to the target circuit ID
        LOOP AT mt_map ASSIGNING FIELD-SYMBOL(<ls_update>) WHERE circuit_id = lv_source_id.
          <ls_update>-circuit_id = lv_target_id.
        ENDLOOP.

        " Part 2 - check: single circuit reached
        lv_sets_count -= 1.
        IF lv_sets_count = 1 AND mv_result2 IS INITIAL.
          mv_result2 = CONV ty_big_int( ls_dist-first_point->x ) * ls_dist-second_point->x.
        ENDIF.
      ENDIF.

      " Part 1 - check: limit reached
      IF lv_edges_processed = lv_limit.
        mv_result1 = calc_result1( ).
      ENDIF.

      CHECK mv_result1 IS NOT INITIAL AND mv_result2 IS NOT INITIAL.
      RETURN.
    ENDLOOP.
  ENDMETHOD.

  METHOD calc_result1.
    TYPES: BEGIN OF ts_size,
             circuit_id TYPE string,
             count      TYPE i,
           END OF ts_size.
    DATA lt_sizes TYPE STANDARD TABLE OF ts_size WITH NON-UNIQUE KEY circuit_id.

    LOOP AT mt_map REFERENCE INTO DATA(lr_map).
      COLLECT VALUE ts_size( circuit_id = lr_map->circuit_id
                             count      = 1 ) INTO lt_sizes.
    ENDLOOP.

    SORT lt_sizes BY count DESCENDING.

    rv_result = 1.
    LOOP AT lt_sizes INTO DATA(ls_size) TO 3.
      rv_result *= ls_size-count.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

