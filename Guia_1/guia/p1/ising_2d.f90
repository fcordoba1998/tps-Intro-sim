! ==========================================================
! programa: ising_2d.f90
! version: 7.0 (FINAL MEJORADA)
! descripcion: Simula el modelo de Ising 2D.
! ==========================================================
program ising_2d
  use ziggurat
  implicit none

  ! --- PARÁMETROS ---
  integer, parameter :: L = 30
  integer, parameter :: N_spins = L * L
  real, parameter :: J = 1.0

  ! --- VARIABLES ---
  integer, dimension(L, L) :: spins
  real :: T, E_total, M_total
  integer :: n_equilib_steps, n_measure_steps, i_loop, measure_count
  real :: sum_M, sum_E, sum_acceptance
  real :: avg_M, avg_E, avg_acceptance
  real :: accepted_fraction_in_step, dummy_acceptance

  ! === EJECUCIÓN ===

  ! 1. LEER PARÁMETROS
  open(unit=10, file="ising_input.dat", status="old")
  read(10, *) T
  read(10, *) n_equilib_steps
  read(10, *) n_measure_steps
  close(10)

  ! 2. INICIALIZAR
  call initialize_spins(spins)
  E_total = calculate_total_E(spins)
  M_total = calculate_total_M(spins)
  write(*, '("T=", F5.3, " | Inicial: E=", F8.2, ", M=", F8.2)') T, E_total, M_total

  ! 3. TERMALIZACIÓN
  do i_loop = 1, n_equilib_steps
    call metropolis_mc_step(spins, T, E_total, M_total, dummy_acceptance)
  end do
  write(*, '("T=", F5.3, " | Termalizado: E=", F8.2, ", M=", F8.2)') T, E_total, M_total

  ! 4. MEDICIÓN
  sum_M = 0.0
  sum_E = 0.0
  sum_acceptance = 0.0
  measure_count = 0

  do i_loop = 1, n_measure_steps
    call metropolis_mc_step(spins, T, E_total, M_total, accepted_fraction_in_step)
    sum_M  = sum_M  + abs(M_total)
    sum_E  = sum_E  + E_total
    sum_acceptance = sum_acceptance + accepted_fraction_in_step
    measure_count = measure_count + 1
  end do

  ! 5. RESULTADOS
  avg_M = sum_M / real(measure_count)
  avg_E = sum_E / real(measure_count)
  avg_acceptance = sum_acceptance / real(measure_count)
  
  write(*, '(F8.4, A, F12.6, A, F12.6, A, F12.6)') T, "   ", avg_M / N_spins, "   ", avg_E / N_spins, "   ", avg_acceptance
  
contains

  ! ==========================================================
  !                 SUBRUTINAS Y FUNCIONES
  ! ==========================================================

  subroutine initialize_spins(grid)
    integer, dimension(L, L), intent(out) :: grid
    integer :: i, j
    do i = 1, L
      do j = 1, L
        if (uni() < 0.5) then
          grid(i, j) = -1
        else
          grid(i, j) = 1
        end if
      end do
    end do
  end subroutine initialize_spins

  ! ----------------------------------------------------------

  subroutine metropolis_mc_step(grid, temp, E, M, acceptance_fraction)
    integer, dimension(L, L), intent(inout) :: grid
    real, intent(in) :: temp
    real, intent(inout) :: E, M
    real, intent(out) :: acceptance_fraction
    
    integer :: k, i_rand, j_rand, s_old
    integer :: i_up, i_down, j_left, j_right
    real :: delta_E, random_num
    integer :: sum_neighbors
    integer :: accepted_count
    
    accepted_count = 0 ! Correcta inicialización a 0 en cada llamada

    do k = 1, N_spins
      i_rand = int(uni() * L) + 1
      j_rand = int(uni() * L) + 1
      s_old = grid(i_rand, j_rand)

      i_up    = i_rand - 1
      if (i_up < 1) i_up = L
      
      i_down  = i_rand + 1
      if (i_down > L) i_down = 1
      
      j_left  = j_rand - 1
      if (j_left < 1) j_left = L
      
      j_right = j_rand + 1
      if (j_right > L) j_right = 1

      sum_neighbors = grid(i_up, j_rand) + grid(i_down, j_rand) + &
                      grid(i_rand, j_left) + grid(i_rand, j_right)
      
      delta_E = 2.0 * J * s_old * sum_neighbors

      if (delta_E <= 0.0) then  ! Usamos <= para ser más robustos
        grid(i_rand, j_rand) = -s_old
        E = E + delta_E
        M = M - 2.0 * s_old
        accepted_count = accepted_count + 1
      else
        random_num = uni()
        if (random_num < exp(-delta_E / temp)) then
          grid(i_rand, j_rand) = -s_old
          E = E + delta_E
          M = M - 2.0 * s_old
          accepted_count = accepted_count + 1
        end if
      end if
    end do
    
    acceptance_fraction = real(accepted_count) / real(N_spins)
  end subroutine metropolis_mc_step

  ! ----------------------------------------------------------

  function calculate_total_E(grid)
    real :: calculate_total_E
    integer, dimension(L,L), intent(in) :: grid
    integer :: i, j, j_right, i_down
    
    calculate_total_E = 0.0
    do i = 1, L
      do j = 1, L
        j_right = j + 1
        if(j_right > L) j_right = 1
        
        i_down = i + 1
        if(i_down > L) i_down = 1
        
        calculate_total_E = calculate_total_E - J * grid(i,j) * (grid(i,j_right) + grid(i,i_down))
      end do
    end do
  end function calculate_total_E

  ! ----------------------------------------------------------

  function calculate_total_M(grid)
    real :: calculate_total_M
    integer, dimension(L,L), intent(in) :: grid
    calculate_total_M = real(sum(grid))
  end function calculate_total_M

end program ising_2d

