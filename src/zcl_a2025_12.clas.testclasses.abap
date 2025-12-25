CLASS ltcl_test DEFINITION FINAL FOR TESTING DURATION LONG RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    DATA mo_cut TYPE REF TO zcl_a2025_12.

    METHODS:
      setup,
      test_part1_example FOR TESTING,
      test_part2_example FOR TESTING.
ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD setup.
    mo_cut = NEW #( ).
  ENDMETHOD.

  METHOD test_part1_example.
    DATA(lt_input) = VALUE string_table(
      ( `0:` )
      ( `###` )
      ( `##.` )
      ( `##.` )
      ( `` )
      ( `1:` )
      ( `###` )
      ( `##.` )
      ( `.##` )
      ( `` )
      ( `2:` )
      ( `.##` )
      ( `###` )
      ( `##.` )
      ( `` )
      ( `3:` )
      ( `##.` )
      ( `###` )
      ( `##.` )
      ( `` )
      ( `4:` )
      ( `###` )
      ( `#..` )
      ( `###` )
      ( `` )
      ( `5:` )
      ( `###` )
      ( `.#.` )
      ( `###` )
      ( `` )
      ( `4x4: 0 0 0 0 2 0` )
      ( `12x5: 1 0 1 0 2 2` )
      ( `12x5: 1 0 1 0 3 2` ) ).

    mo_cut->init_tables( lt_input ).
    DATA(lv_result) = mo_cut->get_result1( ).

    cl_abap_unit_assert=>assert_equals( act = lv_result exp = 2 msg = 'Part 1 failed' ).
  ENDMETHOD.

  METHOD test_part2_example.
*    DATA(lt_input) = VALUE string_table(
*      ( `` ) ).
*
*    mo_cut->init_tables( lt_input ).
*    DATA(lv_result) = mo_cut->get_result2( ).
*
*    cl_abap_unit_assert=>assert_equals( act = lv_result exp =  msg = 'Part 2 failed' ).
  ENDMETHOD.

ENDCLASS.
