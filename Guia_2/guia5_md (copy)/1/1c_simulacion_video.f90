program simulacion_video_1c
    implicit none
    ! --- Parametros ---
    integer, parameter :: N = 200
    double precision, parameter :: T_ref = 1.1d0
    ! CAMBIO 1: Reducimos dt para evitar explosiones al inicio
    double precision, parameter :: dt = 0.001d0 
    double precision, parameter :: gamma = 0.5d0
    integer, parameter :: steps = 20000 
    
    ! --- Variables ---
    double precision :: rho, L
    double precision :: r(N,3), v(N,3), f(N,3)
    double precision :: pot, press
    integer :: step
    character(len=32) :: arg_string

    ! --- Leer argumento de densidad ---
    if (command_argument_count() >= 1) then
        call get_command_argument(1, arg_string)
        read(arg_string, *) rho
    else
        rho = 0.3d0 
    end if
    
    L = (dble(N) / rho)**(1.0d0/3.0d0)

    ! --- Inicializacion ---
    call init_positions(r, L, N)
    call init_velocities(v, T_ref, N)
    
    open(unit=10, file='trayectoria_temp.xyz', status='unknown')

    print *, "Generando video para Rho:", rho, " Caja L:", L

    ! --- Bucle Principal ---
    do step = 1, steps
        call verlet_positions(r, v, f, dt, L, N)
        call force_calculation(r, f, L, N, pot, press)
        call lgv_force(v, f, gamma, T_ref, dt, N)
        call verlet_velocities(v, f, dt, N)
        
        if (mod(step, 50) == 0) then
            call write_xyz(10, r, N, step)
        end if
    end do
    
    close(10)
    print *, "Simulacion terminada."

contains

    subroutine write_xyz(u, r, N, step)
        integer :: u, N, step, i
        double precision :: r(N,3)
        write(u, *) N
        write(u, *) "Step: ", step
        do i = 1, N
            ! CAMBIO 2: Usamos formato libre (*) para evitar asteriscos
            write(u, *) "Ar ", r(i,1), r(i,2), r(i,3)
        end do
    end subroutine write_xyz

    ! --- RUTINAS FISICAS ---
    subroutine verlet_positions(r, v, f, dt, L, N)
        integer :: N, i, k
        double precision :: r(N,3), v(N,3), f(N,3), dt, L
        do i = 1, N
            do k = 1, 3
                r(i,k) = r(i,k) + v(i,k)*dt + 0.5d0*f(i,k)*dt**2
                ! Condiciones periodicas seguras
                if (r(i,k) < 0.0d0) r(i,k) = r(i,k) + L
                if (r(i,k) > L)     r(i,k) = r(i,k) - L
                ! Doble chequeo por si salio muy lejos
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
        double precision :: r(N,3), f(N,3), L, pot, press, vir
        double precision :: rij(3), r2, r6, r12, ff
        f = 0.0d0; pot = 0.0d0; vir = 0.0d0
        do i = 1, N-1
            do j = i+1, N
                r2 = 0.0d0
                do k = 1, 3
                    rij(k) = r(i,k) - r(j,k)
                    if (rij(k) >  0.5d0*L) rij(k) = rij(k) - L
                    if (rij(k) < -0.5d0*L) rij(k) = rij(k) + L
                    r2 = r2 + rij(k)**2
                end do
                if (r2 < 6.25d0) then
                    r2 = 1.0d0 / r2
                    r6 = r2**3; r12 = r6**2
                    ff = 48.0d0 * (r12 - 0.5d0*r6) * r2
                    f(i,:) = f(i,:) + ff * rij(:)
                    f(j,:) = f(j,:) - ff * rij(:)
                    vir = vir + ff * (1.0d0/r2)
                end if
            end do
        end do
        press = (dble(N)/L**3)*1.1d0 + vir/(3.0d0*L**3)
    end subroutine force_calculation

    subroutine lgv_force(v, f, gamma, T, dt, N)
        integer :: N, i, k
        double precision :: v(N,3), f(N,3), gamma, T, dt, sigma, noise
        sigma = sqrt(2.0d0 * gamma * T / dt)
        do i = 1, N
            do k = 1, 3
                call random_number(noise)
                noise = 2.0d0*noise - 1.0d0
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
    end subroutine init_velocities

end program simulacion_video_1c
