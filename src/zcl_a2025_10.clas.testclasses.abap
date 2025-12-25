CLASS ltcl_test DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    DATA mo_cut TYPE REF TO zcl_a2025_10.

    METHODS setup.
    METHODS test_part1_example FOR TESTING.
    METHODS test_part2_example FOR TESTING.
ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD setup.
    mo_cut = NEW #( ).
  ENDMETHOD.

  METHOD test_part1_example.
    DATA(lt_input) = VALUE string_table(
      ( `[.##.] (3) (1,3) (2) (2,3) (0,2) (0,1) {3,5,4,7}` )
      ( `[...#.] (0,2,3,4) (2,3) (0,4) (0,1,2) (1,2,3,4) {7,5,12,7,2}` )
      ( `[.###.#] (0,1,2,3,4) (0,3,4) (0,1,2,4,5) (1,2) {10,11,11,5,10,5}` ) ).

    mo_cut->init_tables( lt_input ).
    DATA(lv_result) = mo_cut->get_result1( ).

    cl_abap_unit_assert=>assert_equals( act = lv_result exp = 7 msg = 'Part 1 failed' ).
  ENDMETHOD.

  METHOD test_part2_example.
    DATA(lt_input) = VALUE string_table(
      ( `[.##.] (3) (1,3) (2) (2,3) (0,2) (0,1) {3,5,4,7}` )
      ( `[...#.] (0,2,3,4) (2,3) (0,4) (0,1,2) (1,2,3,4) {7,5,12,7,2}` )
      ( `[.###.#] (0,1,2,3,4) (0,3,4) (0,1,2,4,5) (1,2) {10,11,11,5,10,5}` ) ).

    mo_cut->init_tables( lt_input ).
    DATA(lv_result) = mo_cut->get_result2( ).

    cl_abap_unit_assert=>assert_equals( act = lv_result exp = 33 msg = 'Part 2 failed' ).
  ENDMETHOD.

ENDCLASS.
