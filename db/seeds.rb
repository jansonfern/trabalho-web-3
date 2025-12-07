# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Create roles
roles = [
  { name: 'admin', description: 'Administrador do sistema com acesso total' },
  { name: 'manager', description: 'Gerente que pode criar e gerenciar produtos e pedidos' },
  { name: 'customer', description: 'Cliente que pode fazer pedidos e avaliar produtos' }
]

roles.each do |role_attrs|
  Role.find_or_create_by!(name: role_attrs[:name]) do |role|
    role.description = role_attrs[:description]
  end
end

puts "Roles criados com sucesso!"
