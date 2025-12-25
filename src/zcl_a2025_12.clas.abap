CLASS zcl_a2025_12 DEFINITION INHERITING FROM zcl_a2025_base PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.

    METHODS:
      init_tables REDEFINITION,
      get_result1 REDEFINITION,
      get_result2 REDEFINITION.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_coord,
        r TYPE i,
        c TYPE i,
      END OF ty_coord,
      tt_coords TYPE STANDARD TABLE OF ty_coord WITH EMPTY KEY,

      BEGIN OF ty_variation,
        coords TYPE tt_coords,
        height TYPE i,
        width  TYPE i,
      END OF ty_variation,
      tt_variations TYPE STANDARD TABLE OF ty_variation WITH EMPTY KEY,

      BEGIN OF ty_shape_def,
        id         TYPE i,
        variations TYPE tt_variations,
        size       TYPE i,
      END OF ty_shape_def,
      tt_shapes TYPE HASHED TABLE OF ty_shape_def WITH UNIQUE KEY id,

      BEGIN OF ty_region,
        id     TYPE i,
        width  TYPE i,
        height TYPE i,
        tasks  TYPE STANDARD TABLE OF i WITH EMPTY KEY,
      END OF ty_region,
      tt_regions TYPE STANDARD TABLE OF ty_region WITH EMPTY KEY,
      tt_int     TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    DATA:
      mt_shapes    TYPE tt_shapes,
      mt_regions   TYPE tt_regions,
      mv_log_count TYPE i.

    METHODS:
      parse_input IMPORTING it_input TYPE string_table,

      generate_variations IMPORTING it_coords      TYPE tt_coords
                          RETURNING VALUE(rt_vars) TYPE tt_variations,

      rotate IMPORTING it_coords        TYPE tt_coords
             RETURNING VALUE(rt_coords) TYPE tt_coords,

      flip IMPORTING it_coords        TYPE tt_coords
           RETURNING VALUE(rt_coords) TYPE tt_coords,

      normalize IMPORTING it_coords        TYPE tt_coords
                RETURNING VALUE(rt_coords) TYPE tt_coords,

      solve_region IMPORTING is_region         TYPE ty_region
                   RETURNING VALUE(rv_success) TYPE abap_bool,

      backtrack IMPORTING it_tasks          TYPE tt_int
                          iv_task_idx       TYPE i
                          iv_width          TYPE i
                          iv_height         TYPE i
                          iv_hint_var_idx   TYPE i DEFAULT 1
                          iv_hint_r         TYPE i DEFAULT 0
                          iv_hint_c         TYPE i DEFAULT 0
                CHANGING  ct_grid           TYPE string_table
                RETURNING VALUE(rv_success) TYPE abap_bool,

      can_place IMPORTING is_variation TYPE ty_variation
                          iv_r         TYPE i
                          iv_c         TYPE i
                          it_grid      TYPE string_table
                RETURNING VALUE(rv_ok) TYPE abap_bool,

      place IMPORTING is_variation TYPE ty_variation
                      iv_r         TYPE i
                      iv_c         TYPE i
            CHANGING  ct_grid      TYPE string_table,

      remove IMPORTING is_variation TYPE ty_variation
                       iv_r         TYPE i
                       iv_c         TYPE i
             CHANGING  ct_grid      TYPE string_table.
ENDCLASS.

CLASS zcl_a2025_12 IMPLEMENTATION.

  METHOD init_tables.
    parse_input( it_input ).
  ENDMETHOD.

  METHOD get_result1.
    rv_sum = REDUCE #( INIT sum = 0
                       FOR region IN mt_regions
                       NEXT sum = sum + COND #( WHEN solve_region( region ) THEN 1 ELSE 0 ) ).
  ENDMETHOD.

  METHOD get_result2.
    rv_sum = 0.
  ENDMETHOD.

  METHOD parse_input.
    DATA: lv_current_id     TYPE i VALUE -1,
          lt_current_buffer TYPE string_table.

    TYPES: BEGIN OF ty_raw_shape, id TYPE i, lines TYPE string_table, END OF ty_raw_shape.
    DATA: lt_raw_shapes_struct TYPE STANDARD TABLE OF ty_raw_shape.

    LOOP AT it_input ASSIGNING FIELD-SYMBOL(<line>).
      DATA(lv_line) = condense( <line> ).

      IF lv_line IS INITIAL.
        IF lv_current_id >= 0 AND lt_current_buffer IS NOT INITIAL.
          APPEND VALUE #( id = lv_current_id lines = lt_current_buffer ) TO lt_raw_shapes_struct.
          lv_current_id = -1.
          CLEAR lt_current_buffer.
        ENDIF.
        CONTINUE.
      ENDIF.

      " Region detection: "4x4: 0 0 0 0 2 0"
      IF contains( val = lv_line sub = 'x' ) AND contains( val = lv_line sub = ':' ) AND lv_line(1) <> '#' AND lv_line(1) <> '.'.
        IF lv_current_id >= 0 AND lt_current_buffer IS NOT INITIAL.
          APPEND VALUE #( id = lv_current_id lines = lt_current_buffer ) TO lt_raw_shapes_struct.
          lv_current_id = -1.
          CLEAR lt_current_buffer.
        ENDIF.

        SPLIT lv_line AT ':' INTO DATA(lv_dim) DATA(lv_counts).
        SPLIT lv_dim AT 'x' INTO DATA(lv_w) DATA(lv_h).
        SPLIT condense( lv_counts ) AT space INTO TABLE DATA(lt_counts_str).

        DATA(lt_tasks) = VALUE tt_int( ).
        LOOP AT lt_counts_str ASSIGNING FIELD-SYMBOL(<cnt>).
          DATA(lv_shape_idx) = sy-tabix - 1.
          DO <cnt> TIMES.
            APPEND lv_shape_idx TO lt_tasks.
          ENDDO.
        ENDLOOP.

        APPEND VALUE #( width = lv_w height = lv_h tasks = lt_tasks ) TO mt_regions.
        CONTINUE.
      ENDIF.

      " Shape ID detection: "0:"
      IF find( val = lv_line regex = '^\d+:$' ) >= 0.
        IF lv_current_id >= 0 AND lt_current_buffer IS NOT INITIAL.
          APPEND VALUE #( id = lv_current_id lines = lt_current_buffer ) TO lt_raw_shapes_struct.
        ENDIF.
        lv_current_id = substring( val = lv_line len = strlen( lv_line ) - 1 ).
        CLEAR lt_current_buffer.
        CONTINUE.
      ENDIF.

      " Shape content
      IF contains( val = lv_line sub = '#' ) OR contains( val = lv_line sub = '.' ).
        APPEND lv_line TO lt_current_buffer.
      ENDIF.
    ENDLOOP.

    IF lv_current_id >= 0 AND lt_current_buffer IS NOT INITIAL.
      APPEND VALUE #( id = lv_current_id lines = lt_current_buffer ) TO lt_raw_shapes_struct.
    ENDIF.

    " Process raw shapes into variations
    LOOP AT lt_raw_shapes_struct ASSIGNING FIELD-SYMBOL(<raw>).
      DATA(lt_coords) = VALUE tt_coords( ).
      LOOP AT <raw>-lines ASSIGNING FIELD-SYMBOL(<shape_line>).
        DATA(lv_r) = sy-tabix - 1.
        DO strlen( <shape_line> ) TIMES.
          DATA(lv_c) = sy-index - 1.
          IF <shape_line>+lv_c(1) = '#'.
            APPEND VALUE #( r = lv_r c = lv_c ) TO lt_coords.
          ENDIF.
        ENDDO.
      ENDLOOP.

      DATA(lt_vars) = generate_variations( lt_coords ).
      " Calculate size from first variation (all have same number of blocks)
      DATA(lv_size) = lines( lt_vars[ 1 ]-coords ).

      INSERT VALUE #( id = <raw>-id variations = lt_vars size = lv_size ) INTO TABLE mt_shapes.
    ENDLOOP.
  ENDMETHOD.

  METHOD generate_variations.
    DATA: lt_unique_keys TYPE HASHED TABLE OF string WITH UNIQUE KEY table_line.
    DATA(lt_current) = it_coords.

    DO 4 TIMES.
      " Add current
      DATA(lt_norm) = normalize( lt_current ).
      " Serialize for uniqueness check
      DATA(lv_key) = REDUCE string( INIT k = || FOR c IN lt_norm NEXT k = k && |{ c-r },{ c-c }| ).
      IF NOT line_exists( lt_unique_keys[ table_line = lv_key ] ).
        INSERT lv_key INTO TABLE lt_unique_keys.

        " Calculate dimensions
        DATA(lv_max_r) = 0.
        DATA(lv_max_c) = 0.
        LOOP AT lt_norm ASSIGNING FIELD-SYMBOL(<c>).
          IF <c>-r > lv_max_r. lv_max_r = <c>-r. ENDIF.
          IF <c>-c > lv_max_c. lv_max_c = <c>-c. ENDIF.
        ENDLOOP.

        APPEND VALUE #( coords = lt_norm height = lv_max_r + 1 width = lv_max_c + 1 ) TO rt_vars.
      ENDIF.

      " Add flipped
      DATA(lt_flipped) = normalize( flip( lt_current ) ).
      lv_key = REDUCE string( INIT k = || FOR c IN lt_flipped NEXT k = k && |{ c-r },{ c-c }| ).
      IF NOT line_exists( lt_unique_keys[ table_line = lv_key ] ).
        INSERT lv_key INTO TABLE lt_unique_keys.

        lv_max_r = 0.
        lv_max_c = 0.
        LOOP AT lt_flipped ASSIGNING FIELD-SYMBOL(<cf>).
          IF <cf>-r > lv_max_r. lv_max_r = <cf>-r. ENDIF.
          IF <cf>-c > lv_max_c. lv_max_c = <cf>-c. ENDIF.
        ENDLOOP.

        APPEND VALUE #( coords = lt_flipped height = lv_max_r + 1 width = lv_max_c + 1 ) TO rt_vars.
      ENDIF.

      " Rotate for next iteration
      lt_current = rotate( lt_current ).
    ENDDO.
  ENDMETHOD.

  METHOD rotate.
    " (r, c) -> (c, -r)
    rt_coords = VALUE #( FOR p IN it_coords ( r = p-c c = -1 * p-r ) ).
  ENDMETHOD.

  METHOD flip.
    " (r, c) -> (r, -c)
    rt_coords = VALUE #( FOR p IN it_coords ( r = p-r c = -1 * p-c ) ).
  ENDMETHOD.

  METHOD normalize.
    IF it_coords IS INITIAL. RETURN. ENDIF.

    DATA(lv_min_r) = it_coords[ 1 ]-r.
    DATA(lv_min_c) = it_coords[ 1 ]-c.

    LOOP AT it_coords ASSIGNING FIELD-SYMBOL(<p>).
      IF <p>-r < lv_min_r. lv_min_r = <p>-r. ENDIF.
      IF <p>-c < lv_min_c. lv_min_c = <p>-c. ENDIF.
    ENDLOOP.

    rt_coords = VALUE #( FOR p IN it_coords ( r = p-r - lv_min_r c = p-c - lv_min_c ) ).

    SORT rt_coords BY r c.
  ENDMETHOD.

  METHOD solve_region.
    " Sort tasks by size descending
    TYPES: BEGIN OF ty_task_info, id TYPE i, size TYPE i, END OF ty_task_info.
    DATA: lt_task_infos TYPE STANDARD TABLE OF ty_task_info.

    DATA(lv_total_area) = 0.
    LOOP AT is_region-tasks ASSIGNING FIELD-SYMBOL(<tid>).
      ASSIGN mt_shapes[ id = <tid> ] TO FIELD-SYMBOL(<shape>).
      APPEND VALUE #( id = <tid> size = <shape>-size ) TO lt_task_infos.
      lv_total_area = lv_total_area + <shape>-size.
    ENDLOOP.

    IF lv_total_area > is_region-width * is_region-height.
      rv_success = abap_false.
      RETURN.
    ENDIF.

    SORT lt_task_infos BY size DESCENDING id ASCENDING.
    DATA(lt_sorted_tasks) = VALUE tt_int( FOR info IN lt_task_infos ( info-id ) ).

    " Initialize grid
    DATA(lt_grid) = VALUE string_table( ).
    DATA(lv_empty_row) = repeat( val = '.' occ = is_region-width ).
    DO is_region-height TIMES.
      APPEND lv_empty_row TO lt_grid.
    ENDDO.

    mv_log_count = 0.
    rv_success = backtrack( EXPORTING it_tasks    = lt_sorted_tasks
                                      iv_task_idx = 1
                                      iv_width    = is_region-width
                                      iv_height   = is_region-height
                            CHANGING  ct_grid     = lt_grid ).
  ENDMETHOD.

  METHOD backtrack.
    mv_log_count = mv_log_count + 1.
    IF mv_log_count MOD 1000 = 0 AND mo_out IS NOT INITIAL.
      mo_out->write( |{ mv_log_count } steps...| ).
    ENDIF.

    IF mv_log_count > 10000. " Just return false
      RETURN.
    ENDIF.

    IF iv_task_idx > lines( it_tasks ).
      rv_success = abap_true.
      RETURN.
    ENDIF.

    DATA(lv_shape_id) = it_tasks[ iv_task_idx ].
    ASSIGN mt_shapes[ id = lv_shape_id ] TO FIELD-SYMBOL(<shape>).

    DATA(lv_start_var_idx) = 1.
    DATA(lv_hint_r)        = 0.
    DATA(lv_hint_c)        = 0.

    IF iv_task_idx > 1.
      IF it_tasks[ iv_task_idx ] = it_tasks[ iv_task_idx - 1 ].
        lv_start_var_idx = iv_hint_var_idx.
        lv_hint_r        = iv_hint_r.
        lv_hint_c        = iv_hint_c.
      ENDIF.
    ENDIF.

    LOOP AT <shape>-variations ASSIGNING FIELD-SYMBOL(<var>).
      DATA(lv_var_idx) = sy-tabix.
      IF lv_var_idx < lv_start_var_idx. CONTINUE. ENDIF.

      IF <var>-height > iv_height OR <var>-width > iv_width.
        CONTINUE.
      ENDIF.

      DATA(lv_max_r) = iv_height - <var>-height.
      DATA(lv_max_c) = iv_width - <var>-width.

      DATA(lv_start_r) = 0.
      IF lv_var_idx = lv_start_var_idx.
        lv_start_r = lv_hint_r.
      ENDIF.

      DO lv_max_r + 1 - lv_start_r TIMES.
        DATA(lv_r) = sy-index - 1 + lv_start_r.

        DATA(lv_start_c) = 0.
        IF lv_var_idx = lv_start_var_idx AND lv_r = lv_hint_r.
          lv_start_c = lv_hint_c.
        ENDIF.

        DO lv_max_c + 1 - lv_start_c TIMES.
          DATA(lv_c) = sy-index - 1 + lv_start_c.

          CHECK can_place( is_variation = <var> iv_r = lv_r iv_c = lv_c it_grid = ct_grid ).

          place( EXPORTING is_variation = <var> iv_r = lv_r iv_c = lv_c CHANGING ct_grid = ct_grid ).

          IF backtrack( EXPORTING it_tasks        = it_tasks
                                  iv_task_idx     = iv_task_idx + 1
                                  iv_width        = iv_width
                                  iv_height       = iv_height
                                  iv_hint_var_idx = lv_var_idx
                                  iv_hint_r       = lv_r
                                  iv_hint_c       = lv_c
                        CHANGING  ct_grid         = ct_grid ).
            rv_success = abap_true.
            RETURN.
          ENDIF.

          remove( EXPORTING is_variation = <var> iv_r = lv_r iv_c = lv_c CHANGING ct_grid = ct_grid ).
        ENDDO.
      ENDDO.
    ENDLOOP.

    rv_success = abap_false.
  ENDMETHOD.

  METHOD can_place.
    rv_ok = abap_true.
    LOOP AT is_variation-coords ASSIGNING FIELD-SYMBOL(<p>).
      DATA(lv_grid_r) = iv_r + <p>-r + 1.
      DATA(lv_grid_c) = iv_c + <p>-c.

      ASSIGN it_grid[ lv_grid_r ] TO FIELD-SYMBOL(<row>).
      IF <row>+lv_grid_c(1) <> '.'.
        rv_ok = abap_false.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD place.
    LOOP AT is_variation-coords ASSIGNING FIELD-SYMBOL(<p>).
      DATA(lv_grid_r) = iv_r + <p>-r + 1.
      DATA(lv_grid_c) = iv_c + <p>-c.

      ASSIGN ct_grid[ lv_grid_r ] TO FIELD-SYMBOL(<row>).
      <row> = replace( val = <row> off = lv_grid_c len = 1 with = '#' ).
    ENDLOOP.
  ENDMETHOD.

  METHOD remove.
    LOOP AT is_variation-coords ASSIGNING FIELD-SYMBOL(<p>).
      DATA(lv_grid_r) = iv_r + <p>-r + 1.
      DATA(lv_grid_c) = iv_c + <p>-c.

      ASSIGN ct_grid[ lv_grid_r ] TO FIELD-SYMBOL(<row>).
      <row> = replace( val = <row> off = lv_grid_c len = 1 with = '.' ).
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
