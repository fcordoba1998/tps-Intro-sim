program lennard_jones_langevin
    implicit none
    ! --- Parametros ---
    integer, parameter :: N = 200
    double precision, parameter :: T_ref = 1.1d0
    double precision, parameter :: dt = 0.002d0
    double precision, parameter :: gamma = 0.5d0
    integer, parameter :: steps = 50000  ! 50 mil pasos es suficiente y rapido
    
    ! --- Variables ---
    double precision :: rho, L
    double precision :: r(N,3), v(N,3), f(N,3)
    double precision :: pot_energy, pressure
    integer :: step
    character(len=32) :: arg_string

    ! --- 1. Leer Densidad desde Argumento ---
    if (command_argument_count() >= 1) then
        call get_command_argument(1, arg_string)
        read(arg_string, *) rho
    else
        rho = 0.8d0 ! Valor por defecto
    end if
    
    ! Calcular lado de la caja
    L = (dble(N) / rho)**(1.0d0/3.0d0)

    ! --- 2. Inicializacion ---
    call init_positions(r, L, N)
    call init_velocities(v, T_ref, N)
    
    ! --- 3. Bucle Principal ---
    do step = 1, steps
        ! a) Primer paso Verlet
        call verlet_positions(r, v, f, dt, L, N)
        
        ! b) Fuerzas y Presion
        call force_calculation(r, f, L, N, pot_energy, pressure)
        
        ! c) Langevin
        call lgv_force(v, f, gamma, T_ref, dt, N)
        
        ! d) Segundo paso Verlet
        call verlet_velocities(v, f, dt, N)
        
        ! e) IMPRIMIR DATOS (Lo que faltaba)
        ! Imprimimos cada 100 pasos: Step, Presion, Energia
        if (mod(step, 100) == 0) then
            print *, step, pressure, pot_energy
        end if
    end do
    
    ! NO imprimimos nada mas al final para no ensuciar el archivo de datos

contains

    ! --- SUBRUTINAS FISICAS ---
    subroutine verlet_positions(r, v, f, dt, L, N)
        integer :: N, i, k
        double precision :: r(N,3), v(N,3), f(N,3), dt, L
        do i = 1, N
            do k = 1, 3
                r(i,k) = r(i,k) + v(i,k)*dt + 0.5d0*f(i,k)*dt**2
                ! Condiciones periodicas
                if (r(i,k) < 0.0d0) r(i,k) = r(i,k) + L
                if (r(i,k) > L)     r(i,k) = r(i,k) - L
            end do
        end do
    end subroutine verlet_positions

    subroutine verlet_velocities(v, f, dt, N)
        integer :: N, i, k
        double precision :: v(N,3), f(N,3), dt
        do i = 1, N
            do k = 1, 3
                v(i,k) = v(i,k) + 0.5d0*f(i,k)*dt
            end do
        end do
    end subroutine verlet_velocities

    subroutine force_calculation(r, f, L, N, pot, press)
        integer :: N, i, j, k
        double precision :: r(N,3), f(N,3), L, pot, press
        double precision :: rij(3), r2, r6, r12, ff, vir
        
        f = 0.0d0
        pot = 0.0d0
        vir = 0.0d0
        
        do i = 1, N-1
            do j = i+1, N
                r2 = 0.0d0
                do k = 1, 3
                    rij(k) = r(i,k) - r(j,k)
                    ! Imagen minima
                    if (rij(k) >  0.5d0*L) rij(k) = rij(k) - L
                    if (rij(k) < -0.5d0*L) rij(k) = rij(k) + L
                    r2 = r2 + rij(k)**2
                end do
                
                if (r2 < 6.25d0) then ! Cutoff 2.5^2
                    r2 = 1.0d0 / r2 ! Ahora es 1/r^2
                    r6 = r2**3
                    r12 = r6**2
                    
                    ff = 48.0d0 * (r12 - 0.5d0*r6) * r2
                    f(i,:) = f(i,:) + ff * rij(:)
                    f(j,:) = f(j,:) - ff * rij(:)
                    
                    pot = pot + 4.0d0 * (r12 - r6)
                    vir = vir + ff * (1.0d0/r2) ! r dot f
                end if
            end do
        end do
        ! Presion = Rho*T + Virial/3V
        press = (dble(N)/L**3)*1.1d0 + vir/(3.0d0*L**3)
    end subroutine force_calculation

    subroutine lgv_force(v, f, gamma, T, dt, N)
        integer :: N, i, k
        double precision :: v(N,3), f(N,3), gamma, T, dt, sigma, noise
        ! Sigma para fluctuacion-disipacion
        sigma = sqrt(2.0d0 * gamma * T / dt)
        do i = 1, N
            do k = 1, 3
                call random_number(noise)
                noise = 2.0d0*noise - 1.0d0 ! Simple uniforme (-1,1) aprox
                f(i,k) = f(i,k) - gamma*v(i,k) + sigma*noise
            end do
        end do
    end subroutine lgv_force

    subroutine init_positions(r, L, N)
        integer :: N, i, ix, iy, iz, n_side
        double precision :: r(N,3), L, delta
        n_side = ceiling(dble(N)**(1.0/3.0))
        delta = L / dble(n_side)
        i = 1
        do ix = 0, n_side-1
            do iy = 0, n_side-1
                do iz = 0, n_side-1
                    if (i <= N) then
                        r(i,1) = (dble(ix) + 0.5d0)*delta
                        r(i,2) = (dble(iy) + 0.5d0)*delta
                        r(i,3) = (dble(iz) + 0.5d0)*delta
                        i = i + 1
                    end if
                end do
            end do
        end do
    end subroutine init_positions

    subroutine init_velocities(v, T, N)
        integer :: N, i, k
        double precision :: v(N,3), T, rnd
        do i = 1, N
            do k = 1, 3
                call random_number(rnd)
                v(i,k) = (rnd - 0.5d0)
            end do
        end do
        ! Aqui se deberia escalar a T, pero para comenzar aleatorio esta ok
    end subroutine init_velocities

end program lennard_jones_langevin
