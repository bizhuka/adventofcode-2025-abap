CLASS ltcl_test DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    DATA mo_cut TYPE REF TO zcl_a2025_11.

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
      ( `aaa: you hhh` )
      ( `you: bbb ccc` )
      ( `bbb: ddd eee` )
      ( `ccc: ddd eee fff` )
      ( `ddd: ggg` )
      ( `eee: out` )
      ( `fff: out` )
      ( `ggg: out` )
      ( `hhh: ccc fff iii` )
      ( `iii: out` ) ).

    mo_cut->init_tables( lt_input ).
    DATA(lv_result) = mo_cut->get_result1( ).

    cl_abap_unit_assert=>assert_equals( act = lv_result exp = 5 msg = 'Part 1 failed' ).
  ENDMETHOD.

  METHOD test_part2_example.
    DATA(lt_input) = VALUE string_table(
      ( `svr: aaa bbb` )
      ( `aaa: fft` )
      ( `fft: ccc` )
      ( `bbb: tty` )
      ( `tty: ccc` )
      ( `ccc: ddd eee` )
      ( `ddd: hub` )
      ( `hub: fff` )
      ( `eee: dac` )
      ( `dac: fff` )
      ( `fff: ggg hhh` )
      ( `ggg: out` )
      ( `hhh: out` ) ).

    mo_cut->init_tables( lt_input ).
    DATA(lv_result) = mo_cut->get_result2( ).

    cl_abap_unit_assert=>assert_equals( act = lv_result exp = 2 msg = 'Part 2 failed' ).
  ENDMETHOD.

ENDCLASS.
