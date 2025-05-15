# The ArchivedUser model maps to the :archived_users table.
# It represents users who have been archived (e.g., former users, deleted accounts).
class ArchivedUser < Sequel::Model(:archived_users)
  unrestrict_primary_key
end