module world_mod
  use cell_mod
  use hashmap_mod
  use iso_fortran_env, only: real64
  implicit none
  private
  public :: World, world_new, world_free, world_tick, world_render

  type :: World
    integer :: tick
    integer, private :: width
    integer, private :: height
    type(HashMap), private :: cells
  end type World

  integer, parameter :: DIRECTIONS(2,8) = reshape([ &
    -1,  1,  0,  1,  1,  1, & ! above
    -1,  0,          1,  0, & ! sides
    -1, -1,  0, -1,  1, -1  & ! below
  ], shape(DIRECTIONS))

contains

  function world_new(width, height) result(w)
    integer, intent(in) :: width, height
    type(World) :: w

    w%width = width
    w%height = height
    w%tick = 0
    w%cells = hashmap_new(width * height)

    call populate_cells(w)
    call prepopulate_neighbours(w)
  end function world_new

  subroutine world_free(w)
    type(World), intent(inout) :: w
    type(CellPtr), pointer :: cells(:)
    integer :: i

    cells => hashmap_get_all_values(w%cells)
    do i = 1, size(cells)
      call cell_free(cells(i)%ptr)
    end do
    call hashmap_free(w%cells)
  end subroutine world_free

  subroutine world_tick(w)
    type(World), intent(inout) :: w
    integer :: i, alive_neighbours
    type(Cell), pointer :: c
    type(CellPtr), pointer :: cells(:)

    cells => hashmap_get_all_values(w%cells)

    ! First determine the action for all cells
    do i = 1, size(cells)
      c => cells(i)%ptr
      alive_neighbours = cell_alive_neighbours(c)
      if (.not. c%alive .and. alive_neighbours == 3) then
        c%next_state = .true.
      else if (alive_neighbours < 2 .or. alive_neighbours > 3) then
        c%next_state = .false.
      else
        c%next_state = c%alive
      end if
    end do

    ! Then execute the determined action for all cells
    do i = 1, size(cells)
      c => cells(i)%ptr
      c%alive = c%next_state
    end do

    w%tick = w%tick + 1
  end subroutine world_tick

  function world_render(w) result(rendering)
    type(World), intent(in) :: w
    type(Cell), pointer :: c
    integer :: x, y, idx, render_size
    character(len=:), allocatable :: rendering

    ! The following is slower
    ! rendering = ''
    ! do y = 0, w%height - 1
    !   do x = 0, w%width - 1
    !     c => cell_at(w, x, y)
    !     if (associated(c)) then
    !       rendering = rendering // cell_to_char(c)
    !     end if
    !   end do
    !   rendering = rendering // new_line('a')
    ! end do

    ! The following is the fastest
    render_size = w%width * w%height + w%height
    allocate(character(len=render_size) :: rendering)
    idx = 1
    do y = 0, w%height - 1
      do x = 0, w%width - 1
        c => cell_at(w, x, y)
        if (associated(c)) then
          rendering(idx:idx) = cell_to_char(c)
          idx = idx + 1
        end if
      end do
      rendering(idx:idx) = new_line('a')
      idx = idx + 1
    end do
    rendering = rendering(1:idx - 1)
  end function world_render

  function cell_at(w, x, y) result(c)
    type(World), intent(in) :: w
    integer, intent(in) :: x, y
    type(Cell), pointer :: c
    character(len=:), allocatable :: key

    key = make_key(x, y)
    c => hashmap_get(w%cells, key)
  end function cell_at

  subroutine populate_cells(w)
    type(World), intent(inout) :: w
    integer :: x, y
    real(real64) :: random
    logical :: alive, success

    do y = 0, w%height - 1
      do x = 0, w%width - 1
        call random_number(random)
        alive = random <= 0.2_real64
        success = add_cell(w, x, y, alive)
      end do
    end do
  end subroutine populate_cells

  function add_cell(w, x, y, alive) result(added)
    type(World), intent(inout) :: w
    integer, intent(in) :: x, y
    logical, intent(in) :: alive
    logical :: added
    type(Cell), pointer :: existing, c
    character(len=:), allocatable :: key
    character(len=64) :: message

    existing => cell_at(w, x, y)
    if (associated(existing)) then
      write(message, '(A,I0,A,I0,A)') 'LocationOccupied(', x, '-', y, ')'
      error stop trim(message)
    end if

    c => cell_new(x, y, alive)
    key = make_key(x, y)
    call hashmap_put(w%cells, key, c)
    added = .true.
  end function add_cell

  subroutine prepopulate_neighbours(w)
    type(World), intent(inout) :: w
    integer :: i, d, x, y, nx, ny
    type(Cell), pointer :: c, neighbour
    type(CellPtr), pointer :: cells(:)

    ! Also builds the values array the timed tick reuses
    cells => hashmap_get_all_values(w%cells)

    do i = 1, size(cells)
      c => cells(i)%ptr
      x = c%x
      y = c%y

      do d = 1, size(DIRECTIONS, 2)
        nx = x + DIRECTIONS(1, d)
        ny = y + DIRECTIONS(2, d)

        if (nx < 0 .or. ny < 0) cycle ! Out of bounds
        if (nx >= w%width .or. ny >= w%height) cycle ! Out of bounds

        neighbour => cell_at(w, nx, ny)
        if (associated(neighbour)) then
          c%neighbour_count = c%neighbour_count + 1
          c%neighbours(c%neighbour_count)%ptr => neighbour
        end if
      end do
    end do
  end subroutine prepopulate_neighbours

  pure function make_key(x, y) result(key)
    integer, intent(in) :: x, y
    character(len=:), allocatable :: key
    character(len=KEY_LEN) :: buffer
    ! character(len=16) :: x_str, y_str

    ! The following is slower
    ! write(x_str, '(I0)') x
    ! write(y_str, '(I0)') y
    ! key = trim(x_str) // '-' // trim(y_str)

    ! The following is the fastest
    write(buffer, '(I0,A,I0)') x, '-', y
    key = trim(buffer)
  end function make_key

end module world_mod
