CLASS zcl_a2025_09 DEFINITION INHERITING FROM zcl_a2025_base PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES: BEGIN OF ts_point,
             x TYPE int4,
             y TYPE int4,
           END OF ts_point,
           tt_point TYPE STANDARD TABLE OF ts_point WITH EMPTY KEY.
    DATA:
      mt_points TYPE tt_point.
    METHODS:
      init_tables REDEFINITION,
      get_result1 REDEFINITION,
      get_result2 REDEFINITION,

      get_area    IMPORTING iv_valid_rect  TYPE abap_bool
                  RETURNING VALUE(rv_area) TYPE ty_big_int,
      is_valid_rect IMPORTING is_p1           TYPE ts_point
                              is_p2           TYPE ts_point
                    RETURNING VALUE(rv_valid) TYPE abap_bool.
ENDCLASS.


CLASS zcl_a2025_09 IMPLEMENTATION.
  METHOD init_tables.
    LOOP AT it_input INTO DATA(lv_line).
      SPLIT lv_line AT ',' INTO DATA(x)
                                DATA(y).
      INSERT VALUE ts_point( x = x
                             y = y ) INTO TABLE mt_points[].
    ENDLOOP.
  ENDMETHOD.

  METHOD get_result1.
    rv_sum = get_area( abap_false ).
  ENDMETHOD.

  METHOD get_result2.
    rv_sum = get_area( abap_true ).
  ENDMETHOD.

  METHOD get_area.
    LOOP AT mt_points ASSIGNING FIELD-SYMBOL(<ls_p1>).
      LOOP AT mt_points ASSIGNING FIELD-SYMBOL(<ls_p2>) FROM sy-tabix + 1.
        " Calculate area for this pair
        DATA(lv_area) = CONV ty_big_int( ( abs( <ls_p1>-x - <ls_p2>-x ) + 1 ) *
                                         ( abs( <ls_p1>-y - <ls_p2>-y ) + 1 ) ).

        " Optimization: Only check validity if area is larger than current max
        CHECK lv_area > rv_area.

        IF iv_valid_rect = abap_true.
          CHECK is_valid_rect( is_p1 = <ls_p1>
                               is_p2 = <ls_p2> ) = abap_true.
        ENDIF.
        rv_area = lv_area.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD is_valid_rect.
    DATA(lv_min_x) = nmin( val1 = is_p1-x val2 = is_p2-x ).
    DATA(lv_max_x) = nmax( val1 = is_p1-x val2 = is_p2-x ).
    DATA(lv_min_y) = nmin( val1 = is_p1-y val2 = is_p2-y ).
    DATA(lv_max_y) = nmax( val1 = is_p1-y val2 = is_p2-y ).

    " Check if any polygon vertex is strictly inside the rectangle
    LOOP AT mt_points TRANSPORTING NO FIELDS WHERE
          x > lv_min_x AND x < lv_max_x
      AND y > lv_min_y AND y < lv_max_y.
      RETURN.
    ENDLOOP.

    DATA(lv_cx) = ( CONV f( lv_min_x ) + CONV f( lv_max_x ) ) / 2.
    DATA(lv_cy) = ( CONV f( lv_min_y ) + CONV f( lv_max_y ) ) / 2.

    DATA(lv_count) = lines( mt_points ).
    LOOP AT mt_points ASSIGNING FIELD-SYMBOL(<lfs_a>).
      ASSIGN mt_points[ COND #( WHEN sy-tabix = lv_count THEN 1 ELSE sy-tabix + 1 ) ] TO FIELD-SYMBOL(<lfs_b>).

      " Check if any polygon edge crosses the rectangle completely
      IF <lfs_a>-x = <lfs_b>-x. " Vertical Edge
        DATA(lv_edge_min_y) = nmin( val1 = <lfs_a>-y val2 = <lfs_b>-y ).
        DATA(lv_edge_max_y) = nmax( val1 = <lfs_a>-y val2 = <lfs_b>-y ).

        IF <lfs_a>-x > lv_min_x AND <lfs_a>-x < lv_max_x AND
           lv_edge_min_y <= lv_min_y AND lv_edge_max_y >= lv_max_y.
          RETURN.
        ENDIF.

      ELSEIF <lfs_a>-y = <lfs_b>-y. " Horizontal Edge
        DATA(lv_edge_min_x) = nmin( val1 = <lfs_a>-x val2 = <lfs_b>-x ).
        DATA(lv_edge_max_x) = nmax( val1 = <lfs_a>-x val2 = <lfs_b>-x ).

        IF <lfs_a>-y > lv_min_y AND <lfs_a>-y < lv_max_y AND
           lv_edge_min_x <= lv_min_x AND lv_edge_max_x >= lv_max_x.
          RETURN.
        ENDIF.
      ENDIF.
    ENDLOOP.

    DATA(lv_intersections) = 0.
    LOOP AT mt_points ASSIGNING <lfs_a>.
      ASSIGN mt_points[ COND #( WHEN sy-tabix = lv_count THEN 1 ELSE sy-tabix + 1 ) ] TO <lfs_b>.
      " Check if center of rectangle is inside polygon (Ray Casting)
      CHECK <lfs_a>-x = <lfs_b>-x " Only consider vertical edges for simplicity in ray casting
        AND <lfs_a>-x > lv_cx.    " Check intersection with ray to the right (x > cx, y = cy)

      DATA(lv_rc_min_y) = nmin( val1 = <lfs_a>-y val2 = <lfs_b>-y ).
      DATA(lv_rc_max_y) = nmax( val1 = <lfs_a>-y val2 = <lfs_b>-y ).

      CHECK lv_cy > lv_rc_min_y AND lv_cy < lv_rc_max_y.
      lv_intersections += 1.
    ENDLOOP.

    " Even intersections = Outside
    " Odd intersections = Inside
    rv_valid = xsdbool( lv_intersections MOD 2 <> 0 ).
  ENDMETHOD.
ENDCLASS.

