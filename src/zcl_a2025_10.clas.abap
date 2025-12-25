CLASS zcl_a2025_10 DEFINITION INHERITING FROM zcl_a2025_base PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    METHODS:
      init_tables REDEFINITION,
      get_result1 REDEFINITION,
      get_result2 REDEFINITION.

  PRIVATE SECTION.
    TYPES:
      ty_2byte TYPE x LENGTH 2,
      tt_int   TYPE STANDARD TABLE OF i WITH EMPTY KEY,
      BEGIN OF ty_machine,
        target_bits     TYPE ty_2byte,
        num_lights      TYPE i,
        buttons         TYPE TABLE OF ty_2byte WITH EMPTY KEY,
        joltage_targets TYPE tt_int,
      END OF ty_machine,
      tt_machines TYPE STANDARD TABLE OF ty_machine WITH EMPTY KEY,
      tt_xstring  TYPE STANDARD TABLE OF ty_2byte WITH EMPTY KEY.

    TYPES:
      tt_decfloat TYPE STANDARD TABLE OF decfloat34 WITH EMPTY KEY,
      tt_matrix   TYPE STANDARD TABLE OF tt_decfloat WITH EMPTY KEY.

    DATA mt_machines TYPE tt_machines.

    " Solver state for Part 2 (Recursion context)
    DATA mt_matrix_float TYPE tt_matrix.
    DATA mt_pivots       TYPE tt_int.
    DATA mt_free_vars    TYPE tt_int.
    DATA mt_bounds       TYPE tt_int.
    DATA mv_aug_col      TYPE i.

    METHODS solve_machine
      IMPORTING is_machine    TYPE ty_machine
      RETURNING VALUE(rv_min) TYPE int8.

    METHODS solve_machine_part2
      IMPORTING is_machine    TYPE ty_machine
      RETURNING VALUE(rv_min) TYPE int8.

    METHODS check_solution
      IMPORTING k               TYPE int8
                free_idx        TYPE i
      RETURNING VALUE(rv_valid) TYPE abap_bool.

    METHODS calculate_cost
      IMPORTING k              TYPE int8
                free_idx       TYPE i
      RETURNING VALUE(rv_cost) TYPE int8.

    METHODS solve_recursive
      IMPORTING
        iv_free_idx    TYPE i
        it_assignment  TYPE tt_int
      CHANGING
        cv_min_presses TYPE int8.

    METHODS parse_line
      IMPORTING iv_line           TYPE string
      RETURNING VALUE(rs_machine) TYPE ty_machine.
ENDCLASS.

CLASS zcl_a2025_10 IMPLEMENTATION.
  METHOD init_tables.
    mt_machines = VALUE #( FOR line IN it_input ( parse_line( line ) ) ).
  ENDMETHOD.

  METHOD parse_line.
    FIND REGEX '\[([.#]+)\]' IN iv_line SUBMATCHES DATA(lv_target_str).
    rs_machine-num_lights = strlen( lv_target_str ).
    DATA(lv_target_x) = VALUE ty_2byte( ).
    DO rs_machine-num_lights TIMES.
      CHECK substring( val = lv_target_str off = sy-index - 1 len = 1 ) = '#'.
      SET BIT sy-index OF lv_target_x TO 1.
    ENDDO.
    rs_machine-target_bits = lv_target_x.

    FIND ALL OCCURRENCES OF REGEX '\(([\d,]+)\)' IN iv_line RESULTS DATA(lt_matches).
    LOOP AT lt_matches INTO DATA(ls_match).
      DATA(lv_btn_content) = substring( val = iv_line off = ls_match-submatches[ 1 ]-offset len = ls_match-submatches[ 1 ]-length ).
      SPLIT lv_btn_content AT ',' INTO TABLE DATA(lt_indices).
      DATA(lv_btn_x) = VALUE ty_2byte( ).
      LOOP AT lt_indices INTO DATA(lv_idx_str).
        SET BIT ( CONV i( lv_idx_str ) + 1 ) OF lv_btn_x TO 1.
      ENDLOOP.
      APPEND lv_btn_x TO rs_machine-buttons.
    ENDLOOP.

    FIND REGEX '\{([\d,]+)\}' IN iv_line SUBMATCHES DATA(lv_joltage_str).
    SPLIT lv_joltage_str AT ',' INTO TABLE DATA(lt_joltage_strs).
    rs_machine-joltage_targets = VALUE #( FOR s IN lt_joltage_strs ( CONV i( s ) ) ).
  ENDMETHOD.

  METHOD get_result1.
    rv_sum = REDUCE #( INIT s = CONV int8( 0 ) FOR m IN mt_machines NEXT s = s + solve_machine( m ) ).
  ENDMETHOD.

  METHOD get_result2.
    rv_sum = REDUCE #( INIT s = CONV int8( 0 ) FOR m IN mt_machines NEXT s = s + solve_machine_part2( m ) ).
  ENDMETHOD.

  METHOD solve_machine.
    DATA(lt_matrix) = VALUE tt_xstring( ).
    DATA(lv_num_vars) = lines( is_machine-buttons ).
    DATA(lv_aug_col) = lv_num_vars + 1.
    DO is_machine-num_lights TIMES.
      DATA(lv_light_idx) = sy-index.
      DATA(lv_row) = VALUE ty_2byte( ).
      LOOP AT is_machine-buttons INTO DATA(lv_btn_bits).
        GET BIT lv_light_idx OF lv_btn_bits INTO DATA(lv_affects).
        IF lv_affects = 1. SET BIT sy-tabix OF lv_row TO 1. ENDIF.
      ENDLOOP.
      GET BIT lv_light_idx OF is_machine-target_bits INTO DATA(lv_target_val).
      IF lv_target_val = 1. SET BIT lv_aug_col OF lv_row TO 1. ENDIF.
      APPEND lv_row TO lt_matrix.
    ENDDO.
    DATA(lv_pivot_row) = 1.
    DATA(lt_pivots) = VALUE tt_int( ).
    DO lv_num_vars TIMES.
      DATA(lv_col) = sy-index.
      DATA(lv_found_row) = 0.
      LOOP AT lt_matrix INTO DATA(lv_curr_row) FROM lv_pivot_row.
        GET BIT lv_col OF lv_curr_row INTO DATA(lv_bit).
        IF lv_bit = 1. lv_found_row = sy-tabix. EXIT. ENDIF.
      ENDLOOP.
      IF lv_found_row > 0.
        IF lv_found_row <> lv_pivot_row.
          DATA(lv_temp) = lt_matrix[ lv_pivot_row ].
          lt_matrix[ lv_pivot_row ] = lt_matrix[ lv_found_row ].
          lt_matrix[ lv_found_row ] = lv_temp.
        ENDIF.
        LOOP AT lt_matrix ASSIGNING FIELD-SYMBOL(<ls_row>).
          IF sy-tabix <> lv_pivot_row.
            GET BIT lv_col OF <ls_row> INTO DATA(lv_r_bit).
            IF lv_r_bit = 1. <ls_row> = <ls_row> BIT-XOR lt_matrix[ lv_pivot_row ]. ENDIF.
          ENDIF.
        ENDLOOP.
        APPEND lv_col TO lt_pivots.
        lv_pivot_row = lv_pivot_row + 1.
      ENDIF.
    ENDDO.
    LOOP AT lt_matrix INTO DATA(lv_check_row) FROM lv_pivot_row.
      GET BIT lv_aug_col OF lv_check_row INTO DATA(lv_res).
      IF lv_res = 1. RETURN. ENDIF.
    ENDLOOP.
    DATA(lt_free_vars) = VALUE tt_int( ).
    DO lv_num_vars TIMES.
      DATA(lv_v) = sy-index.
      IF NOT line_exists( lt_pivots[ table_line = lv_v ] ). APPEND lv_v TO lt_free_vars. ENDIF.
    ENDDO.
    DATA(lv_min_presses) = 999999999.
    DATA(lv_combinations) = 2 ** lines( lt_free_vars ).
    DO lv_combinations TIMES.
      DATA(lv_combo_idx) = sy-index - 1.
      DATA(lv_current_presses) = 0.
      DATA(lt_assignment) = VALUE tt_int( ).
      DO lv_num_vars TIMES. APPEND 0 TO lt_assignment. ENDDO.
      LOOP AT lt_free_vars INTO DATA(lv_free_idx).
        IF ( lv_combo_idx DIV ( 2 ** ( sy-tabix - 1 ) ) ) MOD 2 = 1.
          lt_assignment[ lv_free_idx ] = 1.
          lv_current_presses = lv_current_presses + 1.
        ENDIF.
      ENDLOOP.
      LOOP AT lt_pivots INTO DATA(lv_pivot_col).
        DATA(lv_p_row) = lt_matrix[ sy-tabix ].
        GET BIT lv_aug_col OF lv_p_row INTO DATA(lv_rhs).
        DATA(lv_sum_free) = 0.
        LOOP AT lt_free_vars INTO DATA(lv_f_idx).
          GET BIT lv_f_idx OF lv_p_row INTO DATA(lv_coeff).
          IF lv_coeff = 1 AND lt_assignment[ lv_f_idx ] = 1. lv_sum_free = ( lv_sum_free + 1 ) MOD 2. ENDIF.
        ENDLOOP.
        DATA(lv_val_pivot) = ( lv_rhs + lv_sum_free ) MOD 2.
        lt_assignment[ lv_pivot_col ] = lv_val_pivot.
        IF lv_val_pivot = 1. lv_current_presses = lv_current_presses + 1. ENDIF.
      ENDLOOP.
      IF lv_current_presses < lv_min_presses. lv_min_presses = lv_current_presses. ENDIF.
    ENDDO.
    rv_min = COND #( WHEN lv_min_presses <> 999999999 THEN lv_min_presses ELSE 0 ).
  ENDMETHOD.

  METHOD solve_machine_part2.
    DATA(lv_num_vars) = lines( is_machine-buttons ).
    mv_aug_col = lv_num_vars + 1.
    CLEAR mt_matrix_float.

    DATA(lv_max_target) = REDUCE i( INIT m = 0 FOR t IN is_machine-joltage_targets NEXT m = COND #( WHEN t > m THEN t ELSE m ) ).

    CLEAR mt_bounds.
    LOOP AT is_machine-buttons INTO DATA(lv_btn_bits).
      DATA(lv_min_bound) = lv_max_target.
      LOOP AT is_machine-joltage_targets INTO DATA(lv_target).
        GET BIT sy-tabix OF lv_btn_bits INTO DATA(lv_affects).
        IF lv_affects = 1 AND lv_target < lv_min_bound. lv_min_bound = lv_target. ENDIF.
      ENDLOOP.
      APPEND lv_min_bound TO mt_bounds.
    ENDLOOP.

    LOOP AT is_machine-joltage_targets INTO lv_target.
      DATA(lv_counter_idx) = sy-tabix.
      DATA(lt_row) = VALUE tt_decfloat( ).
      DO mv_aug_col TIMES. APPEND 0 TO lt_row. ENDDO.
      LOOP AT is_machine-buttons INTO lv_btn_bits.
        GET BIT lv_counter_idx OF lv_btn_bits INTO lv_affects.
        IF lv_affects = 1. lt_row[ sy-tabix ] = 1. ENDIF.
      ENDLOOP.
      lt_row[ mv_aug_col ] = lv_target.
      APPEND lt_row TO mt_matrix_float.
    ENDLOOP.

    DATA(lv_pivot_row) = 1.
    CLEAR mt_pivots.
    DO lv_num_vars TIMES.
      DATA(lv_col) = sy-index.
      DATA(lv_found_row) = 0.
      LOOP AT mt_matrix_float INTO DATA(lt_curr_row) FROM lv_pivot_row.
        IF abs( lt_curr_row[ lv_col ] ) > CONV decfloat34( '0.000000001' ).
          lv_found_row = sy-tabix. EXIT.
        ENDIF.
      ENDLOOP.
      IF lv_found_row > 0.
        IF lv_found_row <> lv_pivot_row.
          DATA(lt_temp) = mt_matrix_float[ lv_pivot_row ].
          mt_matrix_float[ lv_pivot_row ] = mt_matrix_float[ lv_found_row ].
          mt_matrix_float[ lv_found_row ] = lt_temp.
        ENDIF.
        DATA(lv_pivot_val) = mt_matrix_float[ lv_pivot_row ][ lv_col ].
        LOOP AT mt_matrix_float[ lv_pivot_row ] ASSIGNING FIELD-SYMBOL(<lv_val>). <lv_val> = <lv_val> / lv_pivot_val. ENDLOOP.
        LOOP AT mt_matrix_float ASSIGNING FIELD-SYMBOL(<lt_row>).
          IF sy-tabix <> lv_pivot_row.
            DATA(lv_factor) = <lt_row>[ lv_col ].
            IF abs( lv_factor ) > CONV decfloat34( '0.000000001' ).
              LOOP AT <lt_row> ASSIGNING <lv_val>. <lv_val> = <lv_val> - ( lv_factor * mt_matrix_float[ lv_pivot_row ][ sy-tabix ] ). ENDLOOP.
            ENDIF.
          ENDIF.
        ENDLOOP.
        APPEND lv_col TO mt_pivots.
        lv_pivot_row = lv_pivot_row + 1.
      ENDIF.
    ENDDO.

    LOOP AT mt_matrix_float INTO DATA(lt_check_row) FROM lv_pivot_row.
      IF abs( lt_check_row[ mv_aug_col ] ) > CONV decfloat34( '0.0001' ).
        RETURN.
      ENDIF.
    ENDLOOP.

    CLEAR mt_free_vars.
    DO lv_num_vars TIMES.
      IF NOT line_exists( mt_pivots[ table_line = sy-index ] ). APPEND sy-index TO mt_free_vars. ENDIF.
    ENDDO.

    IF lines( mt_free_vars ) = 0.
      DATA(lv_presses) = CONV int8( 0 ).
      LOOP AT mt_pivots INTO DATA(lv_p_col).
        DATA(lv_val) = mt_matrix_float[ sy-tabix ][ mv_aug_col ].
        DATA(lv_rounded) = round( val = lv_val dec = 0 ).
        IF abs( lv_val - lv_rounded ) > CONV decfloat34( '0.0001' ) OR lv_rounded < 0. RETURN. ENDIF.
        lv_presses = lv_presses + lv_rounded.
      ENDLOOP.
      rv_min = lv_presses.

    ELSEIF lines( mt_free_vars ) = 1.
      DATA(lv_free_idx) = mt_free_vars[ 1 ].
      DATA(lv_min_k) = CONV int8( 0 ).
      DATA(lv_max_k) = CONV int8( mt_bounds[ lv_free_idx ] ).
      DATA(lv_slope) = CONV decfloat34( 1 ).

      LOOP AT mt_pivots INTO lv_p_col.
        DATA(lv_rhs) = mt_matrix_float[ sy-tabix ][ mv_aug_col ].
        DATA(lv_coeff) = mt_matrix_float[ sy-tabix ][ lv_free_idx ].
        IF abs( lv_coeff ) < CONV decfloat34( '0.000000001' ).
          IF lv_rhs < CONV decfloat34( '-0.0001' ). RETURN. ENDIF.
        ELSEIF lv_coeff > 0.
          DATA(lv_lim) = floor( lv_rhs / lv_coeff ).
          IF lv_lim < lv_max_k. lv_max_k = lv_lim. ENDIF.
        ELSE.
          lv_lim = ceil( lv_rhs / lv_coeff ).
          IF lv_lim > lv_min_k. lv_min_k = lv_lim. ENDIF.
        ENDIF.
        lv_slope = lv_slope - lv_coeff.
      ENDLOOP.

      IF lv_min_k > lv_max_k. RETURN. ENDIF.

      IF lv_slope >= 0.
        DO ( lv_max_k - lv_min_k + 1 ) TIMES.
          DATA(lv_k) = lv_min_k + sy-index - 1.
          IF check_solution( k = lv_k free_idx = lv_free_idx ).
            rv_min = calculate_cost( k = lv_k free_idx = lv_free_idx ).
            RETURN.
          ENDIF.
        ENDDO.
      ELSE.
        DO ( lv_max_k - lv_min_k + 1 ) TIMES.
          lv_k = lv_max_k - sy-index + 1.
          IF check_solution( k = lv_k free_idx = lv_free_idx ).
            rv_min = calculate_cost( k = lv_k free_idx = lv_free_idx ).
            RETURN.
          ENDIF.
        ENDDO.
      ENDIF.
    ELSE.
      DATA(lv_min_p) = CONV int8( 9223372036854775807 ).
      DATA(lt_assign) = VALUE tt_int( ).
      DO lv_num_vars TIMES. APPEND 0 TO lt_assign. ENDDO.
      solve_recursive( EXPORTING iv_free_idx = 1 it_assignment = lt_assign CHANGING cv_min_presses = lv_min_p ).
      rv_min = COND #( WHEN lv_min_p <> 9223372036854775807 THEN lv_min_p ELSE 0 ).
    ENDIF.
  ENDMETHOD.

  METHOD check_solution.
    rv_valid = abap_true.
    LOOP AT mt_pivots INTO DATA(lv_p_col).
      DATA(lv_row_idx) = sy-tabix.
      DATA(lv_rhs) = mt_matrix_float[ lv_row_idx ][ mv_aug_col ].
      DATA(lv_coeff) = mt_matrix_float[ lv_row_idx ][ free_idx ].
      DATA(lv_val) = lv_rhs - ( lv_coeff * k ).
      DATA(lv_rounded) = round( val = lv_val dec = 0 ).
      IF abs( lv_val - lv_rounded ) > CONV decfloat34( '0.0001' ) OR lv_rounded < 0.
        rv_valid = abap_false. RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD calculate_cost.
    rv_cost = k.
    LOOP AT mt_pivots INTO DATA(lv_p_col).
      DATA(lv_row_idx) = sy-tabix.
      DATA(lv_rhs) = mt_matrix_float[ lv_row_idx ][ mv_aug_col ].
      DATA(lv_coeff) = mt_matrix_float[ lv_row_idx ][ free_idx ].
      rv_cost = rv_cost + round( val = ( lv_rhs - ( lv_coeff * k ) ) dec = 0 ).
    ENDLOOP.
  ENDMETHOD.

  METHOD solve_recursive.
    IF iv_free_idx > lines( mt_free_vars ).
      DATA(lv_current_presses) = REDUCE int8( INIT s = CONV int8( 0 ) FOR val IN it_assignment NEXT s = s + val ).
      IF lv_current_presses >= cv_min_presses. RETURN. ENDIF.

      DATA(lt_current_assign) = it_assignment.
      DATA(lv_valid) = abap_true.

      LOOP AT mt_pivots INTO DATA(lv_p_col).
        DATA(lv_row_idx) = sy-tabix.
        DATA(lv_val) = mt_matrix_float[ lv_row_idx ][ mv_aug_col ].
        LOOP AT mt_free_vars INTO DATA(lv_free_col).
          DATA(lv_coeff) = mt_matrix_float[ lv_row_idx ][ lv_free_col ].
          IF abs( lv_coeff ) > CONV decfloat34( '0.000000001' ).
            lv_val = lv_val - ( lv_coeff * lt_current_assign[ lv_free_col ] ).
          ENDIF.
        ENDLOOP.
        DATA(lv_rounded) = round( val = lv_val dec = 0 ).
        IF abs( lv_val - lv_rounded ) > CONV decfloat34( '0.0001' ) OR lv_rounded < 0.
          lv_valid = abap_false. EXIT.
        ENDIF.
        lt_current_assign[ lv_p_col ] = lv_rounded.
        lv_current_presses = lv_current_presses + lv_rounded.
      ENDLOOP.

      IF lv_valid = abap_true AND lv_current_presses < cv_min_presses.
        cv_min_presses = lv_current_presses.
      ENDIF.
      RETURN.
    ENDIF.

    DATA(lv_curr_free_col) = mt_free_vars[ iv_free_idx ].
    DATA(lv_limit) = mt_bounds[ lv_curr_free_col ].

    DO lv_limit + 1 TIMES.
      DATA(lv_k) = sy-index - 1.
      DATA(lv_partial_cost) = REDUCE int8( INIT s = CONV int8( 0 ) FOR f IN mt_free_vars TO iv_free_idx - 1 NEXT s = s + it_assignment[ f ] ).
      lv_partial_cost = lv_partial_cost + lv_k.
      IF lv_partial_cost >= cv_min_presses. EXIT. ENDIF.

      DATA(lt_next_assign) = it_assignment.
      lt_next_assign[ lv_curr_free_col ] = lv_k.

      solve_recursive(
        EXPORTING
          iv_free_idx    = iv_free_idx + 1
          it_assignment  = lt_next_assign
        CHANGING
          cv_min_presses = cv_min_presses
      ).
    ENDDO.
  ENDMETHOD.
ENDCLASS.
