
#
# CBRAIN Project
#
# Copyright (C) 2008-2012
# The Royal Institution for the Advancement of Learning
# McGill University
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.  
#

# Model for JIV files; it's structured as a subdirectory
# with two files: a .header file and a .raw_byte file.
class JivFile < FileCollection

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:
  
  #has_viewer :partial  => "jiv_file", :if  => :is_locally_synced? 
  
  def format_name #:nodoc:
    "JIV"
  end
  
  def self.file_name_pattern #:nodoc:
    /\.jiv$/i
  end
  
  def base_name #:nodoc:
    @base_name ||= self.name.sub(/\.jiv$/, "")
  end
  
  def header_path #:nodoc:
    @header_path ||= self.list_files.map(&:name).find{ |file| file =~ /\.header$/  }
  end
  
  def raw_byte_path #:nodoc:
    @raw_byte_path ||= self.list_files.map(&:name).find{ |file| file =~ /\.raw_byte/  }
  end
  
  def gzipped? #:nodoc:
    @gzipped ||= self.raw_byte_path =~ /\.gz$/
  end

end
