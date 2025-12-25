*"* use this source file for your ABAP unit test classes
CLASS lcl_test DEFINITION FINAL FOR TESTING
  DURATION LONG
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    DATA:
      mo_cut TYPE REF TO zcl_a2025_07. "Class Under Test

    METHODS:
      setup,

      "Test methods
      test_1  FOR TESTING.
ENDCLASS.


CLASS lcl_test IMPLEMENTATION.
  METHOD setup.
    mo_cut = NEW #( ).
  ENDMETHOD.

  METHOD test_1.
    DATA(lt_input) = VALUE string_table(
      ( |.......S.......| )
      ( |...............| )
      ( |.......^.......| )
      ( |...............| )
      ( |......^.^......| )
      ( |...............| )
      ( |.....^.^.^.....| )
      ( |...............| )
      ( |....^.^...^....| )
      ( |...............| )
      ( |...^.^...^.^...| )
      ( |...............| )
      ( |..^...^.....^..| )
      ( |...............| )
      ( |.^.^.^.^.^...^.| )
      ( |...............| ) ).

    mo_cut->init_tables( lt_input[] ).

    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_result1( )
       exp = 21 ).

    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_result2( )
       exp = 40 ).
  ENDMETHOD.
ENDCLASS.
